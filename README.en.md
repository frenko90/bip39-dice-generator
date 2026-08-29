🇮🇹 Italian version: [README.md](README.md)

# BIP39 DICE

BIP39 24-word mnemonic generator using physical D6 dice as an entropy source.

## Description

**BIP39 DICE** is a Bash script designed to generate a 24-word BIP39 mnemonic from physical D6 dice rolls.

The script supports from **1 to 10 D6 dice** and converts each die result into one binary bit:

* odd result → `0`
* even result → `1`

Exactly **256 bits of entropy** are collected. The script then follows the standard BIP39 process:

1. 256 bits of entropy
2. conversion to 32 bytes
3. SHA-256 calculation
4. extraction of the first 8 bits as the checksum
5. entropy + checksum → 264 bits
6. split into 24 groups of 11 bits
7. conversion of the resulting indexes into BIP39 English words
8. final checksum verification

The result is a **24-word BIP39 mnemonic**.

## Requirements

The script is primarily designed to be used on **Tails**, but it may also run on other Unix-like systems with a compatible Bash environment.

Required tools:

* Bash
* `curl`
* `shasum`
* `awk`
* `sed`
* `sort`
* `uniq`
* `wc`
* one or more physical D6 dice

## Installation

No installation is required.

Clone the repository:

```bash
git clone https://github.com/frenko90/bip39-dice.git
cd bip39-dice
```

Make the script executable:

```bash
chmod +x bip39-def.sh
```

Run it:

```bash
./bip39-def.sh
```

Alternatively:

```bash
bash bip39-def.sh
```

## Internet Connection and Offline Mode

The script is designed so that neither the BIP39 wordlist nor other temporary data are permanently stored on the system.

It is important to clarify that **an Internet connection is still required to retrieve the script from GitHub and, at every startup, to download the BIP39 wordlist used by the program**. The wordlist is stored only in a temporary directory and is deleted when the procedure is completed.

The intended procedure is therefore:

1. Start the script while the system has the connection required to retrieve the script and the wordlist.
2. The script downloads the BIP39 wordlist and verifies:

   * expected SHA-256
   * word count (2048)
   * absence of duplicates
   * alphabetical order
   * first and last word
3. Disconnect the system from the network.
4. Manually confirm to the script that the system is offline.
5. Generate the 256 entropy bits using only the dice results.
6. Generate the checksum, 11-bit groups and BIP39 mnemonic.
7. Write down the mnemonic exclusively on a physical backup medium.
8. At the end of the procedure, temporary data is deleted.

**Entropy generation, checksum calculation and mnemonic generation must therefore be performed while the system is offline.**

> **Note:** the script does not automatically modify the system's network configuration. It is the user's responsibility to verify that the system is actually disconnected from the network before generating the entropy.

### Intended workflow

```text
ONLINE
  │
  ├── Retrieve the script from GitHub
  └── Download + verify BIP39 wordlist
          │
          ▼
      DISCONNECT NETWORK
          │
          ▼
OFFLINE
  │
  ├── Enter dice results
  ├── Generate 256 bits
  ├── SHA-256
  ├── Checksum
  ├── 24 groups of 11 bits
  └── BIP39 mnemonic
          │
          ▼
     Write to physical backup
          │
          ▼
     Delete temporary data
```


## Usage

When started, the script asks the user to:

1. download and verify the wordlist;
2. disconnect Tails from the network;
3. manually confirm that Tails is offline;
4. choose the number of D6 dice, from 1 to 10;
5. enter the result of every die;
6. write down the generated mnemonic.

Each die result is converted as follows:

```text
1 → 0
2 → 1
3 → 0
4 → 1
5 → 0
6 → 1
```

The process continues until exactly 256 bits have been generated.

If the selected number of dice does not divide 256 evenly, the final round uses only the number of dice required to reach exactly 256 bits.

### Example

With 10 dice, each complete round produces 10 bits.

The script therefore uses:

```text
25 complete rounds = 250 bits
1 final round       = 6 bits
--------------------------------
Total               = 256 bits
```

## BIP39 Conversion

After collecting the 256 entropy bits, the script calculates:

```text
ENTROPY  = 256 bits
SHA-256  = 256 bits
CHECKSUM = first 8 bits of SHA-256
```

They are then concatenated:

```text
256 bits + 8 bits = 264 bits
```

The 264 bits are split into:

```text
24 × 11-bit groups
```

Each 11-bit group produces an index between:

```text
0 - 2047
```

The index is then used to select the corresponding word from the BIP39 English wordlist.

BIP39 indexes start at **0**. Since the first line of the wordlist represents index `0`, the script uses `INDEX + 1` when accessing the corresponding line with `sed`.

## Verification

Before displaying the final mnemonic, the script verifies:

* 256 bits of entropy
* 32 bytes
* valid SHA-256
* 8-bit checksum
* 264 total bits
* 24 groups of 11 bits
* 24 words
* reconstructed checksum

The final mnemonic is displayed only after all checks pass.

## Security

This project is intended for generating BIP39 seeds using physical entropy.

For real-world seed generation:

* use a trusted and preferably dedicated environment;
* manually verify that Tails is actually offline before entering dice results;
* use reliable physical dice;
* never photograph or digitally copy the mnemonic;
* never store it in a digital file;
* never enter it into websites or online services;
* write it only on the physical backup medium you have chosen;
* never share the mnemonic.

**Anyone who possesses the mnemonic can access the funds associated with the wallet.**

The script does not intentionally save the mnemonic to a permanent file. Temporary data is removed when the procedure ends. However, no script can guarantee forensic removal of sensitive data from system memory.

## Important

This project is not a wallet and does not perform transactions.

It only generates a mnemonic according to the BIP39 standard.

The security of the resulting seed also depends on the operating environment, dice quality, correct execution of the procedure, and secure physical storage of the mnemonic.

## Standards and References

This project follows:

* BIP-39
* BIP-39 English wordlist

The wordlist is obtained from the official Bitcoin BIPs repository.

## License

This project is distributed under the terms specified in the [LICENSE](LICENSE) file.

---
