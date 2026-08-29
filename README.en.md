🇮🇹 Italian version: [README.it.md](README.md)

# BIP39 Dice Generator

A 24-word BIP39 mnemonic generator using physical D6 dice as a source of entropy.

The project is designed to be used in an offline environment, such as [Tails](https://tails.net/), during the actual mnemonic generation process.

## Features

* Supports 1 to 10 D6 dice.
* Converts dice results into bits:

  * odd result → `0`
  * even result → `1`
* Generates exactly 256 bits of entropy.
* Converts entropy into 32 bytes.
* Calculates SHA-256 of the entropy.
* Generates the 8-bit BIP39 checksum.
* Creates the complete 264-bit sequence.
* Splits the sequence into 24 groups of 11 bits.
* Converts the resulting indices into words from the BIP39 English wordlist.
* Verifies the wordlist using SHA-256.
* Verifies the word count and checks for duplicates.
* Verifies alphabetical ordering.
* Performs a final checksum verification.
* Does not permanently store entropy, checksum or mnemonic data.

## Requirements

The script is designed for Unix-like systems with:

* Bash
* `curl`
* `shasum`
* `awk`
* `sed`
* `sort`
* `uniq`

It can be run on macOS and Linux distributions.

## Installation

Clone the repository:

```bash
git clone https://github.com/YOUR-USERNAME/bip39-dice-generator.git
cd bip39-dice-generator
```

Make the script executable:

```bash
chmod +x bip39-dice-generator.sh
```

Run it:

```bash
./bip39-dice-generator.sh
```

## Internet Connection

An Internet connection is required **every time the script is started**.

The script downloads the official English BIP39 wordlist directly from the Bitcoin BIPs repository:

```text
https://raw.githubusercontent.com/bitcoin/bips/master/bip-0039/english.txt
```

The wordlist is stored only inside a temporary directory created using `mktemp`.

Before being used, the wordlist is verified using SHA-256. The script also checks:

* exactly 2048 words;
* no duplicate words;
* alphabetical ordering;
* first word is `abandon`;
* last word is `zoo`.

The temporary directory is removed when the script terminates.

## Generation Procedure

### 1. Preparation

For real-world use, it is recommended to use an operating system booted from external media and intended for offline operation, such as Tails.

Internet access is initially required only to download and verify the BIP39 wordlist.

The script then explicitly asks the user to confirm that the system is offline:

```text
Tails e' OFFLINE? Scrivi OFFLINE per continuare:
```

The script **does not automatically disable the network**.

### 2. Dice Selection

The user can select between 1 and 10 D6 dice.

Each dice result produces one bit:

```text
1 → 0
2 → 1
3 → 0
4 → 1
5 → 0
6 → 1
```

Dice are rolled until exactly 256 bits have been generated.

When 256 is not evenly divisible by the selected number of dice, only the required number of dice are used during the final turn.

### 3. Entropy

The generated 256 bits are displayed and converted into 32 hexadecimal bytes.

The script then calculates:

```text
SHA-256(entropy)
```

### 4. BIP39 Checksum

For a BIP39 mnemonic based on 256 bits of entropy, the checksum consists of the first 8 bits of the SHA-256 hash:

```text
ENTROPY = 256 bits
CHECKSUM = 8 bits
TOTAL = 264 bits
```

### 5. Word Conversion

The 264 bits are divided into:

```text
24 × 11-bit groups
```

Each 11-bit group produces an index between:

```text
0 - 2047
```

The index is used to select the corresponding word from the BIP39 wordlist.

The script uses zero-based indexing:

```text
index 0    → first word
index 2047 → last word
```

### 6. Verification

Before displaying the final result, the script verifies:

* 256 bits of entropy;
* 32 bytes;
* SHA-256;
* 8-bit checksum;
* 264 total bits;
* 24 groups of 11 bits;
* 24 words;
* final checksum.

The mnemonic is displayed only after all checks pass.

## Security

**This project is an entropy and BIP39 mnemonic generation tool. It is not a hardware wallet.**

The security of the resulting mnemonic depends on the entire generation procedure, including:

* quality and randomness of the physical dice;
* correct use of the dice;
* the execution environment;
* operating system security;
* absence of malware;
* correct handling and storage of the mnemonic.

For real-world generation:

1. use physical dice;
2. use a trusted offline environment;
3. verify that the machine is actually offline;
4. do not photograph the mnemonic;
5. do not copy it to the clipboard;
6. do not save it to a digital file;
7. do not enter it into websites;
8. do not store it in cloud services;
9. store it only on a secure physical medium.

**Never use a mnemonic generated during testing to store real funds.**

## Testing

The project includes a test procedure that can be used to verify the complete BIP39 generation process without using physical dice.

The test independently checks configurations using 1 through 10 dice and verifies the complete BIP39 pipeline.

## Disclaimer

This software is provided for educational and experimental purposes.

The author does not guarantee that the software is free from vulnerabilities, defects or issues resulting from the execution environment.

The user is solely responsible for the security of their mnemonic and any funds associated with it.

## License

This project is released under the MIT License. See the [LICENSE](LICENSE) file for the full license text.
