_shuddhi() {
    local cur prev words cword
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    local cmds="clean explain scan batch bench rules stats allow deny undo doctor version help"
    if [ "$COMP_CWORD" -eq 1 ]; then
        COMPREPLY=( $(compgen -W "$cmds --help --version --preset --json --color" -- "$cur") )
        return 0
    fi
    case "$prev" in
        --preset)
            COMPREPLY=( $(compgen -W "conservative balanced strict share_ready" -- "$cur") )
            ;;
        --preset=*)
            COMPREPLY=( $(compgen -W "conservative balanced strict share_ready" -- "${cur#*=}") )
            ;;
        --corpus)
            COMPREPLY=( $(compgen -f -- "$cur") )
            ;;
        allow|deny)
            COMPREPLY=( $(compgen -W "amazon.com youtube.com reddit.com github.com figma.com x.com google.com" -- "$cur") )
            ;;
    esac
}
complete -F _shuddhi shuddhi
