# Everforest Dark Medium — Kakoune
# Palette inspired by sainnhe/everforest

set-face global Default           "rgb:d3c6aa,rgb:2d353b"
set-face global PrimarySelection  "rgb:2d353b,rgb:a7c080"
set-face global SecondarySelection "rgb:2d353b,rgb:83c092"
set-face global PrimaryCursor     "rgb:2d353b,rgb:d3c6aa"
set-face global PrimaryCursorEol  "rgb:2d353b,rgb:d3c6aa"
set-face global SecondaryCursor   "rgb:2d353b,rgb:a7c080"
set-face global LineNumbers       "rgb:859289,rgb:343f44"
set-face global LineNumberCursor  "rgb:d3c6aa,rgb:3d484d"
set-face global MenuForeground    "rgb:d3c6aa,rgb:343f44"
set-face global MenuBackground    "rgb:859289,rgb:343f44"
set-face global MenuInfo          "rgb:a7c080,rgb:343f44"
set-face global Information       "rgb:d3c6aa,rgb:343f44"
set-face global Error             "rgb:e67e80,rgb:343f44"
set-face global StatusLine        "rgb:d3c6aa,rgb:343f44"
set-face global StatusLineMode    "rgb:2d353b,rgb:a7c080"
set-face global StatusLineInfo    "rgb:d3c6aa,rgb:343f44"
set-face global StatusLineValue   "rgb:a7c080,rgb:343f44"
set-face global StatusCursor      "rgb:2d353b,rgb:d3c6aa"
set-face global Prompt            "rgb:d3c6aa,rgb:343f44"
set-face global MatchingChar      "rgb:2d353b,rgb:dbbc7f"
set-face global Whitespace        "rgb:475258"
set-face global BufferPadding     "rgb:859289,rgb:343f44"

set-face global keyword           "rgb:e67e80"
set-face global operator          "rgb:e69875"
set-face global string            "rgb:a7c080"
set-face global value             "rgb:d699b6"
set-face global type              "rgb:dbbc7f"
set-face global function          "rgb:a7c080"
set-face global variable          "rgb:d3c6aa"
set-face global module            "rgb:dbbc7f+i"
set-face global attribute         "rgb:d699b6"
set-face global comment           "rgb:859289"
set-face global documentation     "rgb:859289"
set-face global meta              "rgb:d699b6"
set-face global builtin           "rgb:d699b6+i"

# Markup (Markdown and other prose)
set-face global title             "rgb:e67e80+b"
set-face global header            "rgb:dbbc7f+b"
set-face global bold              "+b"
set-face global italic            "+i"
set-face global mono              "rgb:a7c080"
set-face global block             "rgb:83c092"
set-face global link              "rgb:7fbbb3+u"
set-face global bullet            "rgb:e69875"
set-face global list              "rgb:e69875"

set-face global DiagnosticError   "rgb:e67e80"
set-face global DiagnosticWarning "rgb:dbbc7f"
set-face global DiagnosticInfo    "rgb:7fbbb3"

# Faces and options defined by this config and its plugins
set-face global TrailingWhitespace "rgb:e67e80,rgb:3d484d"
set-face global SearchMatch       "rgb:2d353b,rgb:dbbc7f+b"
set-face global PhantomSelection  "rgb:2d353b,rgb:a7c080+F"
set-face global crosshairs_column "default,rgb:3d484d"
try %{
  set-option global kakeidoscope_faces \
    rgb:e67e80 rgb:dbbc7f rgb:a7c080 rgb:7fbbb3 rgb:83c092 rgb:d699b6
}
