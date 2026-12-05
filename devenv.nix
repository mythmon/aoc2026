{pkgs, ...}: {
  languages.ruby.enable = true;
  packages = with pkgs; [rubocop];
}
