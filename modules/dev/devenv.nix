{
  flake.modules.homeManager.dev = {
    programs.devenv.enable = false;
  };

  persistence.programs.homeManager = {
    devenv = {
      directories = [ ".local/share/devenv" ];
    };
  };
}
