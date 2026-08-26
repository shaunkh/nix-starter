inputs: self: super:
let
  specialArgs = inputs // {
    inherit inputs;
    lib = self;
  };
in
{
  darwinSystem' =
    {
      modules,
      extraModules ? [ ],
    }:
    super.darwinSystem {
      inherit specialArgs;
      modules = [
        ../modules/darwin
      ]
      ++ modules
      ++ [
        inputs.home-manager.darwinModules.home-manager
      ]
      ++ extraModules;
    };
}
