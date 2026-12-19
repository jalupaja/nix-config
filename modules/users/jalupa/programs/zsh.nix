{ pkgs, theme, globals, ... }:
{
  programs.zsh = {
    enable = true;

    autocd = true;
    defaultKeymap = "emacs";
    syntaxHighlighting = {
      enable = true;
    };

		history.share = false;

    shellAliases = {
      #healthy defaults
      cp = "cp -i";
      mv = "mv -i";
      df="df -h";
      du="du -h";
      free="free -m";
      mount="udisksctl mount -b";
      # mount="sudo mount -o uid=$USER";
      umount="udisksctl unmount -b";
      # umount="sudo umount";
      grep="grep -i --colour=auto";
			rg="rg --no-ignore -i";

      # ll stuff
      ll = "ls -lh";
      la = "ls -lah";
      lg = "rg --files --hidden | rg -i";

      # cd stuff
      cdd = "cd ~/Documents";
      cdn = "cd ~/.config/nix-config";
      cdnh = "cd ~/.config/nix-config/modules/users/jalupa";
      cdu = "cd ~/Documents/Uni/4.\\ Master";
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";

      # extra aliases
      s="xdg-open";
      emacs="emacsclient -c -a 'emacs' &";
      vim="nvim";
      pss="ps -aux | grep ";
      e="emacsclient -c";
      g="grep";
      mpvs="mpv --shuffle";
      mpvv="mpv --player-operation-mode=pseudo-gui";
      drag="${pkgs.ripdrag}/bin/ripdrag -b -n";
      term="${globals.term} start --cwd . 2&>/dev/null";
			nix-shell="${pkgs.nix-output-monitor}/bin/nom-shell";
			# mount_phone="${pkgs.simple-mtpfs}/bin/simple-mtpfs";
      sshlm="ssh user@192.168.178.149";
      codex="node ~/Downloads/node_modules/\@openai/codex/bin/codex.js";

      # git stuff
      gita = "git add";
      gits = "git status";
      gitc = "git commit -m";
      gitd = "git diff --ignore-all-space";
      gitds = "git diff --staged --ignore-all-space";
      gitdw = "git diff";
      gitdsw = "git diff --staged";
    };

#		envExtra = ''
## Session Variables
#export LD_LIBRARY_PATH="${pkgs.stdenv.cc.cc.lib}/lib/:/run/opengl-driver/lib/:${pkgs.libGL}/lib/:${pkgs.libxkbcommon}/lib/:${pkgs.fontconfig}/lib/:${pkgs.glibc}/lib";
#		'';

    initContent = ''
# bindkeys
bindkey '^H' backward-kill-word

# Functions
clip() {
  if [ -t 0 ]; then
      cliphist decode $(cliphist list | head -n 1 | awk '{print $1}')
  else
      cliphist store
  fi
}

calc()
{
    echo "$1" | bc -l
}

alarm()
{
  sleep $(echo "$1 * 60" | bc)
  for i in $(seq 1 10); do
    notify-send -u 'critical' "NOW " $i
  done
}

simple_crypt()
{
  cd ~/repos/simple_crypt
  nix-shell --run "python simple_crypt.py -- $@"
}

cpRAW()
{
  # copy raw images, matching current exports from parent folder to current folder
  jpgFiles=($(\ls -1 *.jpg))
  cp $(echo "''${jpgFiles[@]}" | sed -e 's/jpg/ARW/ig' | sed -e 's/ / ..\//g' | sed -e 's/^/..\//') .
}

mvRAW()
{
  # copy raw images, matching current exports from parent folder to current folder
  jpgFiles=($(\ls -1 *.jpg))
  mv $(echo "''${jpgFiles[@]}" | sed -e 's/jpg/ARW/ig' | sed -e 's/ / ..\//g' | sed -e 's/^/..\//') .
}

# penetration testing setup
wl="$HOME/Documents/CTFs/wordlists"

printf '\e]4;1;rgb:${theme.color_second}\e\\\e[31m'
date=$(date | awk '{print $4}')
printf "%*s\n" $(((''${#date}+$COLUMNS)/2)) "$date"
unset date

printf '\e]4;1;rgb:${theme.color_first}\e\\\e[31m'

echo '
       ___  ________  ___       ___  ___  ________  ________
      |\  \|\   __  \|\  \     |\  \|\  \|\   __  \|\   __  \
      \ \  \ \  \|\  \ \  \    \ \  \\\\\  \ \  \|\  \ \  \|\  \
    __ \ \  \ \   __  \ \  \    \ \  \\\\\  \ \   ____\ \   __  \
   |\  \\\_\  \ \  \ \  \ \  \____\ \  \\\\\  \ \  \___|\ \  \ \  \
   \ \________\ \__\ \__\ \_______\ \_______\ \__\    \ \__\ \__\
    \|________|\|__|\|__|\|_______|\|_______|\|__|     \|__|\|__|

'
    '';

    prezto = {
      enable = true;

      color = true;
      caseSensitive = false;
      editor = {
        dotExpansion = true;
      };

      prompt = {
        pwdLength = "short";
      };

      utility = {
        safeOps = false;
      };
    };
  };
}
