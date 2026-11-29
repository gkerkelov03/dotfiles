function age-encrypt --description 'Encrypt a file with a passphrase, then with the post-quantum age key'
    if test (count $argv) -ne 2
        echo "usage: age-encrypt <input file> <output file>" >&2
        return 1
    end

    set -l input $argv[1]
    set -l output $argv[2]
    set -l keyfile ~/other/age-key.txt

    if not test -f $input
        echo "age-encrypt: '$input' is not a regular file" >&2
        return 1
    end
    if test -e $output
        echo "age-encrypt: '$output' already exists, refusing to overwrite" >&2
        return 1
    end
    if not test -f $keyfile
        echo "age-encrypt: key file '$keyfile' not found" >&2
        return 1
    end

    set -l recipient (age-keygen -y $keyfile)
    if test -z "$recipient"
        echo "age-encrypt: could not read the public key from '$keyfile'" >&2
        return 1
    end

    # inner layer: passphrase, outer layer: post-quantum key
    age -p $input | age -r $recipient -o $output
    set -l st $pipestatus

    for s in $st
        if test $s -ne 0
            echo "age-encrypt: encryption failed" >&2
            rm -f $output
            return 1
        end
    end

    echo "Encrypted '$input' -> '$output'"
end
