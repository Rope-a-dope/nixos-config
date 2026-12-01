provide-module config-editing %{
  # Editing defaults
  set-option global tabstop 2
  set-option global indentwidth 2
  set-option global scrolloff 2,2

  # Toggle line comments
  map global normal '#' ':comment-line<ret>' -docstring 'Toggle line comments'

  # Line numbers: absolute on cursor line, relative elsewhere
  hook global WinCreate .* %{
    add-highlighter window/number-lines number-lines -relative -hlcursor -separator " "
  }

  # Matching delimiters
  add-highlighter global/matching show-matching -previous

  # Insert mode: warm yellow cursor (normal mode uses the colorscheme's cursor)
  hook global ModeChange (push|pop):.*:insert %{
    set-face window PrimaryCursor black,bright-yellow+F
    set-face window PrimaryCursorEol black,bright-yellow
  }

  # Restore normal-mode cursor faces when leaving insert mode
  hook global ModeChange (push|pop):insert:.* %{
    unset-face window PrimaryCursor
    unset-face window PrimaryCursorEol
  }

  # Show indentation whitespace without visible dots, tabs, or line-break markers
  add-highlighter global/whitespace show-whitespaces -spc " " -tab "" -lf "" -nbsp ""

  # Highlight trailing whitespace
  # Colour-neutral fallback; colorschemes may override it
  set-face global TrailingWhitespace Error
  add-highlighter global/trailing-whitespace regex \h+$ 0:TrailingWhitespace

  map global user c ':cursorcolumn<ret>' -docstring 'Toggle cursor column'
}
