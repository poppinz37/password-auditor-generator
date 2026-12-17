#!/bin/bash

# Resolve the project directory
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"


# Password Auditor and Generator
# Cybersecurity Portfolio Project

# Character sets

lowercase="abcdefghijklmnopqrstuvwxyz"

uppercase="ABCDEFGHIJKLMNOPQRSTUVWXYZ"

numbers="0123456789"

special='!@#$%^&*()-_=+'

all_characters="${lowercase}${uppercase}${numbers}${special}"

# Validate password length
validate_length() {

    local length="$1"

    if [[ "$length" =~ ^[0-9]+$ ]] && (( length >= 8 && length <= 128 )); then
        return 0
    else
        return 1
    fi

}

# Build a character pool from selected categories
build_character_pool() {

    local selected_pool=""

    local seen_lower=0
    local seen_upper=0
    local seen_numbers=0
    local seen_special=0

    if (( $# == 0 )); then
        printf '%s' "$all_characters"
        return 0
    fi

    for choice in "$@"; do

        case "$choice" in
            lower)
                if (( seen_lower == 0 )); then
                    selected_pool+="$lowercase"
                    seen_lower=1
                fi
                ;;

            upper)
                if (( seen_upper == 0 )); then
                    selected_pool+="$uppercase"
                    seen_upper=1
                fi
                ;;

            numbers)
                if (( seen_numbers == 0 )); then
                    selected_pool+="$numbers"
                    seen_numbers=1
                fi
                ;;

            special)
                if (( seen_special == 0 )); then
                    selected_pool+="$special"
                    seen_special=1
                fi
                ;;

            *)
                echo "Error: Invalid character category: $choice" >&2
                return 1
                ;;
        esac

    done

    printf '%s' "$selected_pool"
}

# Select one random character from a character pool
get_random_character() {

    local pool="$1"
    local pool_length=${#pool}
    local limit=$(( 256 / pool_length * pool_length ))
    local random_byte

    while true; do

        random_byte=$(od -An -N1 -tu1 < /dev/urandom) || return 1

        (( random_byte < limit )) || continue

        local character_index=$(( random_byte % pool_length ))

        printf '%s' "${pool:character_index:1}"
        return 0

    done
}

# Shuffle password characters using Fisher-Yates
shuffle_password() {

    local -a characters
    local password="$1"
    local i
    local j
    local temp

    for (( i=0; i<${#password}; i++ )); do
        characters[i]="${password:i:1}"
    done

    for (( i=${#characters[@]}-1; i>0; i-- )); do

        j=$(od -An -N1 -tu1 < /dev/urandom) || return 1

        (( j < 256 - (256 % (i + 1)) )) || {
            (( i++ ))
            continue
        }

        j=$(( j % (i + 1) ))

        temp="${characters[i]}"
        characters[i]="${characters[j]}"
        characters[j]="$temp"

    done

    printf '%s' "${characters[@]}"
}

#Generate a random password
generate_password() {

    local password_length="$1"
    local password=""
    local character_pool
    local category_pool
    local character

    if ! validate_length "$password_length"; then
        echo "Error: Password length must be between 8 and 128." >&2
        return 1
    fi

    shift

    character_pool=$(build_character_pool "$@") || return 1

    local pool_length=${#character_pool}

    if (( pool_length == 0 )); then
        echo "Error: Character pool is empty." >&2
        return 1
    fi

    local seen_lower=0
    local seen_upper=0
    local seen_numbers=0
    local seen_special=0

    for choice in "$@"; do

        case "$choice" in

            lower)
                (( seen_lower )) && continue
                seen_lower=1
                category_pool="$lowercase"
                ;;

            upper)
                (( seen_upper )) && continue
                seen_upper=1
                category_pool="$uppercase"
                ;;

            numbers)
                (( seen_numbers )) && continue
                seen_numbers=1
                category_pool="$numbers"
                ;;

            special)
                (( seen_special )) && continue
                seen_special=1
                category_pool="$special"
                ;;

        esac

        character=$(get_random_character "$category_pool") || return 1
        password+="$character"

    done

    if (( ${#password} > password_length )); then
        echo "Error: Too many required categories for password length." >&2
        return 1
    fi

    while (( ${#password} < password_length )); do

        character=$(get_random_character "$character_pool") || return 1
        password+="$character"

    done

    password=$(shuffle_password "$password") || return 1

    printf '%s' "$password"
}

# Calculate password entropy
calculate_entropy() {

    local password_length="$1"
    local character_pool

    if ! validate_length "$password_length"; then
        echo "Error: Password length must be between 8 and 128." >&2
        return 1
    fi

    shift

    character_pool=$(build_character_pool "$@") || return 1

    local pool_length=${#character_pool}

    awk -v pass_len="$password_length" -v pool="$pool_length" \
    'BEGIN {
        entropy = pass_len * (log(pool) / log(2))
        printf "Estimated entropy: %.2f bits\n", entropy
    }'
}

# Audit password strength
audit_password() {

    local password
    local score=0
    local length
    local word
    local normalized_password
    local dictionary_match=0

    read -r -s -p "Enter password to audit: " password
    printf '\n'

    length=${#password}

    echo "===== PASSWORD AUDIT ====="

    # Check length
    if (( length >= 12 )); then
        echo "[PASS] Password length"
        ((score++))
    else
        echo "[FAIL] Password length"
    fi

    # Check lowercase
    if [[ "$password" =~ [a-z] ]]; then
        echo "[PASS] Lowercase characters"
        ((score++))
    else
        echo "[FAIL] Lowercase characters"
    fi

    # Check uppercase
    if [[ "$password" =~ [A-Z] ]]; then
        echo "[PASS] Uppercase characters"
        ((score++))
    else
        echo "[FAIL] Uppercase characters"
    fi

    # Check numbers
    if [[ "$password" =~ [0-9] ]]; then
        echo "[PASS] Numbers"
        ((score++))
    else
        echo "[FAIL] Numbers"
    fi

    # Check special characters
    if [[ "$password" =~ [^a-zA-Z0-9] ]]; then
        echo "[PASS] Special characters"
        ((score++))
    else
        echo "[FAIL] Special characters"
    fi

        # Check repeated characters
    if [[ "$password" =~ (.)\1{2,} ]]; then
        echo "[FAIL] Excessive repeated characters"
    else
        echo "[PASS] Repeated character check"
        ((score++))
    fi

    # Verify dictionary wordlist exists
    if [[ ! -f "$SCRIPT_DIR/wordlists/common-passwords.txt" ]]; then
        echo "Error: Dictionary wordlist not found." >&2
        unset password
        return 1
    fi

        # Check against common password words
    normalized_password="${password,,}"

    while IFS= read -r word || [[ -n "$word" ]]; do

        [[ -z "$word" ]] && continue

        if [[ "$normalized_password" == *"${word,,}"* ]]; then
            dictionary_match=1
            break
        fi

    done < "$SCRIPT_DIR/wordlists/common-passwords.txt"

    if (( dictionary_match == 1 )); then
        echo "[FAIL] Common dictionary word detected"
    else
        echo "[PASS] Dictionary check"
        ((score++))
    fi
    echo "--------------------------"
    echo "Score: $score/7"

    unset password
}

# Identify common hash formats
identify_hash() {

    local hash="$1"

    if [[ -z "$hash" ]]; then
        echo "Error: Please provide a hash."
        return 1
    fi

    case "$hash" in

        '$2a$'*|'$2b$'*|'$2y$'*)
            echo "Possible format: bcrypt"
            ;;

        '$6$'*)
            echo "Possible format: SHA-512 crypt"
            ;;

        '$5$'*)
            echo "Possible format: SHA-256 crypt"
            ;;

        '$1$'*)
            echo "Possible format: MD5 crypt"
            ;;

        *)
            echo "Unknown or unsupported hash format."
            ;;

    esac
}

set -o pipefail

# Display usage instructions
show_usage() {

    echo "Password Auditor and Generator"
    echo
    echo "Usage:"
    echo "  ./password-tool.sh generate LENGTH [CATEGORIES]"
    echo "  ./password-tool.sh audit"
    echo "  ./password-tool.sh identify HASH"
    echo "  ./password-tool.sh help"
    echo
    echo "Categories:"
    echo "  lower upper numbers special"
}


# Main command-line interface
main() {

    local command="${1:-}"

    case "$command" in

        generate)
            shift

            if (( $# < 1 )); then
                echo "Error: Specify password length."
                return 1
            fi

            generate_password "$@" || return 1
            printf '\n'
            ;;

        audit)
            audit_password
            ;;

        identify)
            shift

            if (( $# != 1 )); then
                echo "Error: Provide exactly one hash."
                return 1
            fi

            identify_hash "$1"
            ;;

        help|--help|-h)
            show_usage
            ;;

        *)
            echo "Error: Unknown command."
            show_usage
            return 1
            ;;

    esac
}


# Execute main only when the script is run directly
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
