function tab -d "Set the current terminal tab name"
    if test (count $argv) -eq 0
        echo "Usage: tab <name>"
        return 1
    end
    printf '\e]1;%s\a' "$argv"
end
