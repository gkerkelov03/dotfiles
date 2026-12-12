fish_add_path --path --move $HOME/.local/share/mise/shims $HOME/.local/bin

set -gx BAT_THEME ansi
set -Ux TIME_STYLE '+%d/%m/%Y %H:%M' #time format for eza and ls mainly

# Set the default fish_greeting to nothing, otherwise it prints "Welcome to fish"
set -g fish_greeting

# load caelestia color scheme
cat ~/.local/state/caelestia/sequences.txt 2>/dev/null

if status is-interactive

    # the terminal width in call-fastfetch is calculated too early otherwise and is wrong
    sleep 0.01
    call-fastfetch

    atuin init fish --disable-up-arrow --disable-ctrl-r | source
    tv init fish | source

    set -U fish_key_bindings fish_vi_key_bindings
    set -U nvm_default_version lts

    set -U tide_character_icon \U000f016c
    set -U tide_character_vi_icon_default \U000f016c
    set -U tide_character_vi_icon_visual \U000f016c
    set -U tide_character_vi_icon_insert \U000f016c
    set -U tide_character_vi_icon_replace \U000f016d

    # projectdo
    abbr pb --function projectdo_build
    abbr pr --function projectdo_run
    abbr pt --function projectdo_test

    #tools
    abbr lg lazygit
    abbr ld lazydocker
    abbr v nvim
    abbr y yazi
    abbr c cd
    abbr cp cp -r

    #git
    abbr gd 'git diff'
    abbr ga 'git add'
    abbr gaa 'git add -A'
    abbr gl 'git log'
    abbr gp 'git push'
    abbr gpl 'git pull'
    abbr gc --set-cursor 'git commit -m "%"'
    abbr gs git-status
    abbr gacp git-add-commit-push

    #trash-cli
    abbr t trash-put
    abbr te 'trash-empty 30' # older than 30 days; edit the number before running if you want
    abbr rm 'don\'t use rm use trash-cli (t)'

    #chezmoi 
    abbr cs 'chezmoi status'
    abbr ca 'chezmoi apply'
    abbr cr 'chezmoi re-add ~/.config/'
    abbr cdiff 'chezmoi diff'

    #eza
    alias l="eza -1 --icons --git --group-directories-first --color-scale --mounts"
    alias ls="eza -a1 --icons --git --group-directories-first --color-scale --mounts"
    alias lsl="eza -la --icons --octal-permissions --group --git --header --group-directories-first --color-scale --created --mounts --modified"
    alias lsls="eza -la --icons --total-size --octal-permissions --group --git --header --group-directories-first --color-scale --created --mounts --modified"

    alias cat="bat"
    alias neo="neo-matrix --defaultbg --colormode=16"
    alias paste="wl-paste"
    alias yt="gophertube"

    alias chezmoi-run-scripts="chezmoi apply --include=scripts"
    alias refresh-mirrors="sudo systemctl start reflector.service"
    alias restart-caelestia="caelestia shell -k; caelestia shell -d"

    # fish calls this after loading the key binding preset, so these
    # survive any reload or switch of fish_key_bindings
    function fish_user_key_bindings
        # Vim mode clipboard
        bind -M default yy fish_clipboard_copy
        bind -M default Y fish_clipboard_copy
        bind -M default p fish_clipboard_paste
        bind -M visual -m default y 'fish_clipboard_copy; commandline -f end-selection repaint-mode'
        bind -M visual p 'commandline -f kill-selection; fish_clipboard_paste'

        # Empty enter
        bind -M default enter go-back-on-empty-enter-press
        bind -M insert enter go-back-on-empty-enter-press
    end

    function ask
        claude -p "$argv"
    end

    function man --description 'tldr page, falling back to man'
        tldr $argv 2>/dev/null; or command man $argv
    end

    function git-add-commit-push --description 'add -A, commit -m "save", push'
        git add -A; and git commit -m save; and git push
    end

    function mkcd --description 'create a directory and cd into it'
        mkdir -p $argv[1]; and cd $argv[1]
    end
    function mkcd --description 'create a directory and cd into it'
        mkdir -p $argv[1]; and cd $argv[1]
    end

    function delete --description 'rm -rf, then warn to use trash-put instead'
        command rm -rf $argv
        set -l rc $status

        if test $rc -eq 0
            gum-helper show-info "Successfully deleted $argv"
        else
            gum-helper show-error "Failed to delete $argv (exit code $rc)"
        end

        gum-helper show-warning "Use trash-put to move files into the trash"
        return $rc
    end

    function copy --description 'copy file contents or stdin to clipboard'
        if test (count $argv) -gt 0
            wl-copy <$argv[1]
            gum-helper show-info "Successfully copied $argv[1]"
        else
            wl-copy
            gum-helper show-info "Successfully copied"
        end

    end

    function auto_ls --on-variable PWD --description 'list directory contents after cd'
        l
    end
end
