function c --description 'Jump into ~/Developer (or ~/Projects), or a project under it'
    set -l root (__c_root)
    or begin
        echo "c: neither ~/Developer nor ~/Projects exists" >&2
        return 1
    end
    if test (count $argv) -eq 0
        cd $root
    else
        cd $root/$argv[1]
    end
end
