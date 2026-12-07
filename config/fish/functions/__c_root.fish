# Print the folder `c` jumps into: ~/Developer, or ~/Projects when
# ~/Developer does not exist. Fails when neither exists.
function __c_root
    for dir in $HOME/Developer $HOME/Projects
        if test -d $dir
            printf '%s\n' $dir
            return 0
        end
    end
    return 1
end
