# Password Auditor and Generator

A Bash-based cybersecurity utility that generates random passwords, audits password characteristics, estimates password entropy, and identifies common password hash formats.

Developed as a practical Linux and cybersecurity portfolio project.

## Features

### 1. Password Generation
- Generates passwords between 8 and 128 characters.
- Supports lowercase letters, uppercase letters, numbers and special characters.
- Allows users to select character categories.
- Ensures every selected category is represented.
- Uses `/dev/urandom` as its random source.
- Uses rejection sampling to avoid modulo bias when selecting characters.

### 2. Password Auditing
Evaluates password characteristics, including:
- Password length.
- Lowercase letters.
- Uppercase letters.
- Numbers.
- Special characters.
- Consecutive repeated characters.
- Matches against a local common-password wordlist.

The tool provides a simple checklist-based score out of seven.

### 3. Password Entropy Estimation
Includes a function for estimating password entropy using:

"Entropy = Password Length × log₂(Character Pool Size)"

This is a mathematical estimate based on the assumed character pool and random selection.

### 4. Hash Format Identification
Recognizes common hash-format prefixes, including:
- bcrypt
- SHA-512 crypt
- SHA-256 crypt
- MD5 crypt

This feature identifies possible formats; it does not crack passwords or verify hashes.

## Project Structure

password-auditor-generator/
├── LICENSE
├── .gitignore
├── README.md
├── password-tool.sh
├── logs/
├── screenshots/
├── tests/
│   └── test-password-tool.sh
└── wordlists/
    └── common-passwords.txt

## Requirements

- Linux operating system.
- Bash 4 or newer.
- `awk`
- `od`
- Standard Linux utilities.
- Access to `/dev/urandom`.

Kali Linux is the development environment used for this project.

## Installation

Clone the repository:

"git clone git@github.com:poppinz37/password-auditor-generator.git"

Enter the project directory:

"cd password-auditor-generator"

Make the script executable:

"chmod +x password-tool.sh"

## Usage

### Display Help

"./password-tool.sh help"

### Generate a Password

Generate a 16-character password:

"./password-tool.sh generate 16"

Generate a password using lowercase, uppercase and numeric characters:

"./password-tool.sh generate 16 lower upper numbers"

Available categories:

| Category |     Description     |
|----------|---------------------|
| lower    | Lowercase letters   |
| upper    | Uppercase letters   |
| numbers  | Numeric characters  |
| special  | Special characters  |

### Audit a Password

"./password-tool.sh audit"

The password is entered silently through the terminal.

### Identify a Hash Format

"./password-tool.sh identify '$6$salt$examplehash'"

The example is illustrative and is not a real password hash.

## Automated Testing

Run the automated test suite:

"bash tests/test-password-tool.sh"

The current test suite checks:
- Password generation length.
- Selected character categories.
- Hash format identification.
- Help command functionality.

## Security Considerations

- Password generation uses the operating system's `/dev/urandom` source.
- Password audit input is hidden during terminal entry.
- The audit function does not intentionally write the entered password to a log file.
- Generated passwords are displayed in the terminal. Handle them carefully.
- Never use real personal passwords as test data.

## Limitations

- The audit score is a simple checklist, not a professional password-strength measurement.
- Dictionary detection uses substring matching and can produce false positives.
- The included common-password wordlist is deliberately small and illustrative.
- Hash identification is based on recognizable prefixes and does not validate hash authenticity.
- Entropy estimates assume uniformly random character selection.

## Technologies Used

- Bash
- Linux
- `awk`
- `od`
- SHA-related hash-format recognition
- Git and GitHub

## Project Purpose

This project demonstrates practical skills in:

- Bash scripting and automation.
- Linux command-line operations.
- Random number handling.
- Input validation.
- Password security fundamentals.
- Basic hash-format recognition.
- Automated shell testing.
- Git version control.

## License

See the LICENSE file for licensing information.
