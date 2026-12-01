{ pkgs-unstable, ... }:

{
  xdg.desktopEntries.zathura = {
    name = "Zathura";
    comment = "Lightweight PDF viewer";
    exec = "${pkgs-unstable.zathura}/bin/zathura %f";
    terminal = false;
    type = "Application";
    categories = [
      "Office"
      "Viewer"
    ];
    mimeType = [ "application/pdf" ];
  };
}
