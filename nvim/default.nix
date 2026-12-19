{ config, pkgs, ... }:

{
	programs.neovim =
	{
		enable = true;
		defaultEditor = true;
	};

	environment.systemPackages = with pkgs;
	[
		zathura										# PDF viewer
		imv											# image viewer
		ghostty										# Terminal
		ghostscript									# Nvim utility
		imagemagick									# Nvim utility
		lua-language-server							# LSP
		gopls										# LSP
		dockerfile-language-server					# LSP
		nixd										# LSP
		clang-tools									# LSP
	];

	# Default apps, written to /etc/xdg/mimeapps.list
	xdg.mime.defaultApplications =
	{
		"application/pdf" = "org.pwmt.zathura.desktop";
		"image/png"       = "imv.desktop";
		"image/jpeg"      = "imv.desktop";
		"image/gif"       = "imv.desktop";
		"image/webp"      = "imv.desktop";
		"text/html"       = "brave-browser.desktop";
	};

	# Ghostty as Cinnamon's default terminal
	programs.dconf.profiles.user.databases =
	[
		{
			settings."org/cinnamon/desktop/default-applications/terminal".exec = "ghostty";
		}
	];

	system.activationScripts.create_vimrc =
	{
		text = ''
			mkdir -p /home/vicente/.config/nvim
			cp -rT --no-preserve=mode ${./config} /home/vicente/.config/nvim
			chown -R vicente:users /home/vicente/.config/nvim
		'';
	};

	system.activationScripts.ghostty_config =
	{
		text = ''
			mkdir -p /home/vicente/.config/ghostty
			cp --no-preserve=mode ${./ghostty/config} /home/vicente/.config/ghostty/config
			chown -R vicente:users /home/vicente/.config/ghostty
		'';
	};

	systemd.services.install-vim-plugins =
	{
		description = "Install Vim plugins after SSH is ready";
		wantedBy = [ "default.target" ];
		after = [ "network-online.target" ];
		wants = [ "network-online.target" ];
		restartTriggers = [ ./config/lua/plugins.lua ];
		serviceConfig =
		{
			Type = "oneshot";
			RemainAfterExit = true;
			User = "vicente";
			ExecStart = "${config.programs.neovim.finalPackage}/bin/nvim --headless \"+Lazy! sync\" +qa";
		};
	};
}
