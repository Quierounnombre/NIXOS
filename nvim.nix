{ config, pkgs, ... }:

{
	system.activationScripts.create_vimrc =
	{
		text = ''
		'';
	};

	# Create a service since i need ssh to be online
	systemd.services.install-vim-plugins =
	{
		description = "Install Vim plugins after SSH is ready";
		wantedBy = [ "default.target" ];
		after = [ "network-online.target" ];
		wants = [ "network-online.target" ];
		serviceConfig =
		{
			Type = "oneshot";
			User = "vicente";
			ExecStart = "${pkgs.neovim}/bin/nvim --headless \"+Lazy! sync\" +qa";
		};
	};
}
