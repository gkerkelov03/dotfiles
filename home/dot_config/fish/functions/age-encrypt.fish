function age-encrypt --description 'Encrypt a file with a passphrase, then with the post-quantum age key'
    if test (count $argv) -ne 2
        echo "usage: age-encrypt <input file> <output file>" >&2
        return 1
    end
    if test -e $argv[2]
        echo "age-encrypt: '$argv[2]' already exists" >&2
        return 1
    end

    set -l recipient (age-keygen -y ~/other/age-key.txt); or return 1

    # inner layer: passphrase, outer layer: post-quantum key
    age -p $argv[1] | age -r $recipient -o $argv[2]
    set -l st $pipestatus
    if test "$st" != "0 0"
        rm -f $argv[2]
        return 1
    end
end
