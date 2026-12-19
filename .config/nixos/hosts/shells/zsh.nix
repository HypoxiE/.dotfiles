{
  config,
  pkgs,
  ...
}: {
  # environment.systemPackages = with pkgs; [
  # ];

  programs.zsh = {
    enable = true;
    shellAliases = {
      scol = "${config.environment.etc."set_themes".source}/main.py";
      wset = "${config.environment.etc."set_wallpapers".source}/main.py";

      nohup = "nohup 2>&1 > ~/logs/nohup.out";
      update = "nix flake update --flake ~/.dotfiles/.config/nixos";

      py = "python3";
      venv = ''
        if [ -d "venv" ]; then
            source venv/bin/activate
        elif [ -d ".venv" ]; then
            source .venv/bin/activate
        else
            printf "ERROR: venv not found!\n"
        fi
      '';
      cvenv = "python -m venv .venv";

      gita = "git add .";
      gitc = "git commit -m";
      gits = "git status";

      shd = "shutdown";
      off = "poweroff";
      hb = "sudo systemctl hibernate";
    };

    shellInit = ''
      fastfetch
    '';

    interactiveShellInit = ''
      bindkey -e
      bindkey "^[[3~" delete-char
      tabs -4
      eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"

      function rebuild {
      	if [ $# -gt 0 ]; then
      		commit_msg="$*"
      		git -C ~/.dotfiles add . && git -C ~/.dotfiles commit -m "$commit_msg"
      	fi

      	local bats=(/sys/class/power_supply/BAT*(N))

      	if (( ''${#bats} > 0 )); then
      	    echo "detected laptop"
      	    sudo nixos-rebuild switch --flake ~/.dotfiles/.config/nixos#laptop
      	else
      	    echo "detected pc"
      	    sudo nixos-rebuild switch --flake ~/.dotfiles/.config/nixos#pc
      	fi
      }

      function files {
      	local dir
      	if [ -n "$1" ]; then
      		dir=$(zoxide query -l "$1" | fzf --height 40% --reverse)
      	else
      		dir=$(zoxide query -l | fzf --height 40% --reverse)
      	fi

      	if [ -n "$dir" ] && [ -d "$dir" ]; then
      		cd "$dir"
      	fi
      }
      open() {
      	xdg-open "$@" & disown
      }

      cp() {
        rsync -ah --info=progress2 "$@"
      }
      mvr() {
        rsync -ah --info=progress2 --remove-source-files "$@"
      }
    '';

    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
  };
}
