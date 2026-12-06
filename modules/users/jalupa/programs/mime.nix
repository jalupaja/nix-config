{ pkgs, globals, ... }:
let
  browser = pkgs.writeShellScript "default-browser" ''
    exec ${globals.browser} "$@"
  '';
  associations = {
    # https://developer.mozilla.org/en-US/docs/Web/HTTP/Basics_of_HTTP/MIME_types/Common_types

    # web
    "text/html" = [ "default-browser.desktop" ];
    "application/xhtml+xml" = [ "default-browser.desktop" ];
    "x-scheme-handler/http" = [ "default-browser.desktop" ];
    "x-scheme-handler/https" = [ "default-browser.desktop" ];

    # image
    "image/png" = [ "${globals.image}.desktop" ];
    "image/jpeg" = [ "${globals.image}.desktop" ];
    "image/webp" = [ "${globals.image}.desktop" ];
    "image/gif" = [ "${globals.image}.desktop" ];
    "image/bmp" = [ "${globals.image}.desktop" ];
    "image/svg+xml" = [ "${globals.image}.desktop" ];
    "image/tiff" = [ "${globals.image}.desktop" ];
    "image/apng" = [ "${globals.image}.desktop" ];
    "image/vnd.microsoft.icon" = [ "${globals.image}.desktop" ];

    # video
    "video/mp4" = [ "${globals.video}.desktop" ];
    "video/mpeg" = [ "${globals.video}.desktop" ];
    "video/x-matroska" = [ "${globals.video}.desktop" ];
    "video/webm" = [ "${globals.video}.desktop" ];
    "video/ogg" = [ "${globals.video}.desktop" ];
    "video/x-msvideo" = [ "${globals.video}.desktop" ];

    # documents
    "application/pdf" = [ "org.pwmt.${globals.pdf}-pdf-mupdf.desktop" ];
    "application/msword" = [ "writer.desktop" ];
    "application/rtf" = [ "writer.desktop" ];
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = [ "writer.desktop" ];
    "application/vnd.oasis.opendocument.text" = [ "writer.desktop" ];
    "application/vnd.ms-excel" = [ "calc.desktop" ];
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = [ "calc.desktop" ];
    "application/vnd.oasis.opendocument.spreadsheet" = [ "calc.desktop" ];
    "text/csv" = [ "calc.desktop" ];
    "application/vnd.ms-powerpoint" = [ "impress.desktop" ];
    "application/vnd.openxmlformats-officedocument.presentationml.presentation" = [ "impress.desktop" ];
    "application/vnd.oasis.opendocument.presentation" = [ "impress.desktop" ];
    "application/vnd.oasis.opendocument.graphics" = [ "draw.desktop" ];
    "application/vnd.oasis.opendocument.base" = [ "base.desktop" ];

    "text/plain" = [ "nvim.desktop" ];
    "text/markdown" = [ "nvim.desktop" ];

    # archives
    "application/zip" = [ "org.gnome.FileRoller.desktop" ];
    "application/x-7z-compressed" = [ "org.gnome.FileRoller.desktop" ];
    "application/vnd.rar" = [ "org.gnome.FileRoller.desktop" ];
    "application/x-tar" = [ "org.gnome.FileRoller.desktop" ];
    "application/x-bzip" = [ "org.gnome.FileRoller.desktop" ];
    "application/x-bzip2" = [ "org.gnome.FileRoller.desktop" ];
    "application/x-bzip2-compressed-tar" = [ "org.gnome.FileRoller.desktop" ];
    "application/x-compressed-tar" = [ "org.gnome.FileRoller.desktop" ];
    "application/x-xz" = [ "org.gnome.FileRoller.desktop" ];
    "application/x-xz-compressed-tar" = [ "org.gnome.FileRoller.desktop" ];
    "application/gzip" = [ "org.gnome.FileRoller.desktop" ];

    "inode/directory" = [ "thunar.desktop" ];
  };
in
{
  home.packages = [ pkgs.file-roller pkgs.thunar ];
  home.sessionVariables = {
    BROWSER = toString browser;
    TERMINAL = globals.term;
  };

  xdg.desktopEntries.default-browser = {
    name = "Default Browser";
    exec = "${browser} %U";
    mimeType = [ "text/html" "application/xhtml+xml" "x-scheme-handler/http" "x-scheme-handler/https" ];
    noDisplay = true;
  };

  xdg.terminal-exec = {
    enable = true;
    settings.default = [ "org.wezfurlong.${globals.term}.desktop" ];
  };

  xdg.mimeApps = {
    enable = true;
    associations.added = associations;
    defaultApplications = associations;
  };
}
