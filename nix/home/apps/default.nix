{ self, inputs, ... }:
{
  flake.homeModules."apps" =
{...}: {
  imports = [
    self.homeModules."apps-chat"
    self.homeModules."apps-music"
  ];
}
;
}
