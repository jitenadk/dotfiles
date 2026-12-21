# fish shell. Settings for this computer only can go in ~/.config/fish/local.fish
if status is-interactive
    # Prompt, per-folder environments, and smarter cd
    command -q starship; and starship init fish | source
    command -q direnv; and direnv hook fish | source
    command -q zoxide; and zoxide init fish --cmd cd | source

    # Better ls
    if command -q eza
        alias ls 'eza --icons --group-directories-first -1 -l'
    end
    abbr l 'ls'
    abbr la 'ls -a'
    abbr ll 'ls -l'
    abbr lla 'ls -la'

    # Git
    abbr lg 'lazygit'
    abbr gs 'git status'
    abbr gd 'git diff'
    abbr ga 'git add .'
    abbr gc 'git commit -am'
    abbr gl 'git log --oneline --graph'
    abbr gp 'git push'
    abbr gpl 'git pull'
    abbr gsw 'git switch'
    abbr gb 'git branch'

    # Update the system (and AUR packages, if yay is installed)
    alias update 'command -q yay; and yay -Syu; or sudo pacman -Syu'
    # Reload the shell after editing it
    alias reshell 'qs -p ~/dotfiles/shell kill; qs -p ~/dotfiles/shell -d'

    # Marks each prompt so foot can jump between them (Ctrl+Shift+Z / X)
    function mark_prompt_start --on-event fish_prompt
        echo -en "\e]133;A\e\\"
    end
end

test -f ~/.config/fish/local.fish; and source ~/.config/fish/local.fish
