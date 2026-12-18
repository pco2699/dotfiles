function fzf_select_file
  set -l query (commandline)
  set -l fzf_flags --height 40% --reverse --preview 'head -100 {}'
  if test -n "$query"
    set fzf_flags $fzf_flags --query "$query"
  end

  # Use fd if available, otherwise fall back to find
  if command -q fd
    fd --type f | fzf $fzf_flags | read -l line
  else if command -q ag
    ag -l | fzf $fzf_flags | read -l line
  else
    find . -type f 2>/dev/null | fzf $fzf_flags | read -l line
  end

  if test -n "$line"
    commandline "$EDITOR $line"
    commandline -f execute
  end
end
