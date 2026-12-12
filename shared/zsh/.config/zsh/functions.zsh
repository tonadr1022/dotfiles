chdir() {
    mkdir -p -- "${1:?directory required}" && cd -- "$1"
}

cpphere() {
    local examples=${${(%):-%x}:A:h:h:h:h:h}/examples
    cp -n "$examples/clang"/.{clang-format,clang-tidy,editorconfig} .
}

cmakehere() {
    local examples=${${(%):-%x}:A:h:h:h:h:h}/examples
    cp -Rn "$examples/cmake/." .
}

setclangd() {
    printf 'CompileFlags:\n  CompilationDatabase: %s\n' "${1:?build directory required}" > .clangd
}

rc() {
    fc -ln -1 > run.sh && chmod +x run.sh
}

nf() {
    local file
    file=$(fzf) && nvim -- "$file"
}

ff() {
    local tmp cwd result
    tmp=$(mktemp) || return
    yazi --cwd-file="$tmp" "$@"
    result=$?
    cwd=$(<"$tmp")
    rm -f -- "$tmp"
    [[ -z $cwd || $cwd == "$PWD" ]] || builtin cd -- "$cwd" || return
    return "$result"
}
