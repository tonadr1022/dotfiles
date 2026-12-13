local api = vim.api
local lsp = vim.lsp

local function has_kind(action, kind)
  return action.kind == kind or vim.startswith(action.kind or "", kind .. ".")
end

local function diagnostics_for_client(buf, client)
  local diagnostics = vim.diagnostic.get(buf, { namespace = lsp.diagnostic.get_namespace(client.id) })
  client:_provider_foreach("textDocument/diagnostic", function(provider)
    local namespace = lsp.diagnostic.get_namespace(client.id, true, provider.identifier)
    vim.list_extend(diagnostics, vim.diagnostic.get(buf, { namespace = namespace }))
  end)
  return lsp.diagnostic.from(diagnostics)
end

-- Commands, resource changes, and annotated edits need individual review.
local function buffer_edits(action, uri, version)
  local edit = action.edit
  if action.command or not edit or next(edit.changeAnnotations or {}) then
    return
  end
  if edit.documentChanges then
    local change = edit.documentChanges[1]
    local doc = change and change.textDocument
    if #edit.documentChanges == 1 and doc and doc.uri == uri then
      if type(doc.version) ~= "number" or doc.version == version then
        return change.edits
      end
    end
  elseif edit.changes and vim.tbl_count(edit.changes) == 1 then
    return edit.changes[uri]
  end
end

local function same_diagnostic(a, b)
  for _, left in ipairs(a.diagnostics) do
    for _, right in ipairs(b.diagnostics) do
      if left.message == right.message and vim.deep_equal(left.range, right.range) then
        return true
      end
    end
  end
  return false
end

local function overlaps(a, b)
  for _, left in ipairs(a.edits or {}) do
    for _, right in ipairs(b.edits or {}) do
      if left.first == right.first or (left.first < right.last and right.first < left.last) then
        return true
      end
    end
  end
  return false
end

local function apply_quick_fixes(buf, results)
  local uri = vim.uri_from_bufnr(buf)
  local lines = api.nvim_buf_get_lines(buf, 0, -1, false)
  local candidates = {}
  for client_id, result in pairs(results) do
    local client = lsp.get_client_by_id(client_id)
    for _, action in ipairs(result.result or {}) do
      if client and has_kind(action, "quickfix") and not action.disabled and next(action.diagnostics or {}) then
        local edits = buffer_edits(action, uri, lsp.util.buf_versions[buf])
        local function byte_position(pos)
          local line = lines[pos.line + 1] or ""
          local col = vim.str_byteindex(line, client.offset_encoding, pos.character, false)
          return { line = pos.line, character = col }, api.nvim_buf_get_offset(buf, pos.line) + col
        end
        candidates[#candidates + 1] = {
          diagnostics = action.diagnostics,
          edits = edits and vim.tbl_map(function(edit)
            local start, first = byte_position(edit.range.start)
            local finish, last = byte_position(edit.range["end"])
            return {
              edit = { range = { start = start, ["end"] = finish }, newText = edit.newText },
              first = first,
              last = last,
            }
          end, edits),
        }
      end
    end
  end

  local fixes, edits = {}, {}
  for i, candidate in ipairs(candidates) do
    local conflict = false
    for j, other in ipairs(candidates) do
      if i ~= j and not vim.deep_equal(candidate.edits, other.edits) then
        conflict = conflict or same_diagnostic(candidate, other) or overlaps(candidate, other)
      end
    end
    if
      not conflict
      and next(candidate.edits or {})
      and not vim.iter(fixes):any(function(fix)
        return vim.deep_equal(fix, candidate.edits)
      end)
    then
      fixes[#fixes + 1] = candidate.edits
      for _, edit in ipairs(candidate.edits) do
        edits[#edits + 1] = edit.edit
      end
    end
  end

  if #edits > 0 then
    lsp.util.apply_text_edits(edits, buf, "utf-8")
    vim.notify(("Applied %d buffer quick fix(es). Use Space c f to review any remaining diagnostics."):format(#fixes))
  else
    vim.notify("No unambiguous buffer quick fixes available. Use Space c f to review individual suggestions.")
  end
end

return function()
  local buf = api.nvim_get_current_buf()
  local tick = api.nvim_buf_get_changedtick(buf)
  local last_line = api.nvim_buf_line_count(buf) - 1
  local last_text = api.nvim_buf_get_lines(buf, last_line, last_line + 1, false)[1]
  lsp.buf_request_all(buf, "textDocument/codeAction", function(client)
    return {
      textDocument = lsp.util.make_text_document_params(buf),
      range = {
        start = { line = 0, character = 0 },
        ["end"] = { line = last_line, character = vim.str_utfindex(last_text, client.offset_encoding) },
      },
      context = {
        only = { "source.fixAll", "quickfix" },
        diagnostics = diagnostics_for_client(buf, client),
        triggerKind = lsp.protocol.CodeActionTriggerKind.Invoked,
      },
    }
  end, function(results)
    if api.nvim_get_current_buf() ~= buf or api.nvim_buf_get_changedtick(buf) ~= tick then
      return
    end
    for _, result in pairs(results) do
      for _, action in ipairs(result.result or {}) do
        if has_kind(action, "source.fixAll") and not action.disabled then
          lsp.buf.code_action({
            context = { only = { "source.fixAll" }, diagnostics = {} },
            filter = function(fix)
              return not fix.disabled
            end,
            apply = true,
          })
          return
        end
      end
    end
    apply_quick_fixes(buf, results)
  end)
end
