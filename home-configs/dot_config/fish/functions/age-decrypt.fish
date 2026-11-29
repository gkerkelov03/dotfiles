function age-decrypt --description 'Decrypt a file made by age-encrypt (post-quantum key layer, then passphrase layer)'
    if test (count $argv) -ne 2
        echo "usage: age-decrypt <input> <output>" >&2
        return 1
    end

    set -l input $argv[1]
    set -l output $argv[2]
    set -l keyfile ~/other/age-key.txt

    if not test -f $input
        echo "age-decrypt: '$input' is not a regular file" >&2
        return 1
    end
    if test -e $output
        echo "age-decrypt: '$output' already exists, refusing to overwrite" >&2
        return 1
    end
    if not test -f $keyfile
        echo "age-decrypt: key file '$keyfile' not found" >&2
        return 1
    end

    # outer layer: post-quantum identity, inner layer: passphrase
    age -d -i $keyfile $input | age -d -o $output
    set -l st $pipestatus

    for s in $st
        if test $s -ne 0
            echo "age-decrypt: decryption failed" >&2
            rm -f $output
            return 1
        end
    end

    echo "Decrypted '$input' -> '$output'"
end
