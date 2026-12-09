function age-decrypt --description 'Decrypt a file made by age-encrypt'
    if test (count $argv) -ne 2
        echo "usage: age-decrypt <input file> <output file>" >&2
        return 1
    end

    if test -e $argv[2]
        echo "age-decrypt: '$argv[2]' already exists" >&2
        return 1
    end

    age -d -i ~/other/age-key.txt $argv[1] | age -d -o $argv[2]

    set -l st $pipestatus
    if test "$st" != "0 0"
        rm -f $argv[2]
        return 1
    end
end
