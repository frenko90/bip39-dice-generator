🇮🇹 Italian version: [README.md](README.md)

# BIP39 DICE

BIP39 24-word mnemonic generator using physical D6 dice as an entropy source.

## Description

**BIP39 DICE** is a Bash script designed to generate a 24-word BIP39 mnemonic from the results of one or more physical D6 dice.

The script supports **1 to 10 D6 dice**.

Dice results are first converted into bits:

```text
1, 3, 5 → 0
2, 4, 6 → 1
```

The resulting bits are then processed using a **Von Neumann extractor**:

```text
00 → discard
01 → 0
10 → 1
11 → discard
```

This removes bias between the `0` and `1` outcomes without requiring prior knowledge of the actual bias, assuming independent dice rolls and a stable source distribution.

The script continues collecting and processing dice results until exactly **256 bits of entropy** have been obtained.

It then performs the standard BIP39 procedure:

1. 256 bits of entropy
2. conversion to 32 bytes
3. SHA-256 of the entropy
4. extraction of the first 8 bits as checksum
5. entropy + checksum → 264 bits
6. split into 24 groups of 11 bits
7. conversion to indexes in the English BIP39 wordlist
8. final checksum verification

The result is a **24-word BIP39 mnemonic**.

## Why Von Neumann?

A physical D6 may not be perfectly balanced. In practice, it is not realistic to assume that the user knows the exact probability distribution of a particular physical die.

With the simple mapping:

```text
odd  → 0
even → 1
```

any imbalance between odd and even results is transferred directly to the generated bits.

The Von Neumann extractor removes this specific bias:

```text
01 → 0
10 → 1

00 → discard
11 → discard
```

If the probability of a `0` is `p` and the probability of a `1` is `1-p`:

```text
P(01) = p(1-p)
P(10) = (1-p)p
```

The two probabilities are identical.

Therefore the retained output bits are unbiased without requiring `p = 0.5`.

### Important assumption

The Von Neumann extractor does not remove correlations between rolls.

The procedure assumes that individual rolls are independent and that the source distribution does not change significantly during the generation process.

## Efficiency

The price of increased robustness to bias is lower efficiency.

With a perfectly balanced source:

```text
00 → 25% → discard
01 → 25% → 0
10 → 25% → 1
11 → 25% → discard
```

Therefore, on average:

```text
1 output bit every 2 dice rolls
```

The exact number of rolls required to obtain 256 bits is therefore **not predetermined**.

When using 10 dice, the program still processes up to 10 results per round and preserves an unmatched bit between rounds when necessary.

## Requirements

The script is primarily intended to run on **Tails**, but it can also run on other Unix-like systems compatible with Bash.

Required:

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

No traditional installation is required.

Clone the repository:

```bash
git clone https://github.com/frenko90/bip39-dice-generator.git
cd bip39-dice-generator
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

The script is designed not to permanently store the BIP39 wordlist or other temporary data on the system.

It is important to clarify that **an Internet connection is still required to retrieve the script from GitHub and, at every run, to download the BIP39 wordlist used by the program**.

The wordlist is stored only in a temporary directory and is deleted when the procedure ends.

The intended procedure is:

1. Start the script while the system has the connection required to retrieve the script and wordlist.
2. The script downloads the BIP39 wordlist and verifies:
   * expected SHA-256
   * word count (2048)
   * absence of duplicates
   * alphabetical order
   * first and last word
3. Disconnect the system from the network.
4. Manually confirm to the script that the system is offline.
5. Choose between 1 and 10 D6 dice.
6. Enter the dice results.
7. The script applies the Von Neumann extractor until 256 bits have been obtained.
8. Generate the checksum, 11-bit groups and BIP39 mnemonic.
9. Write the mnemonic only on a physical backup medium.
10. Temporary data is deleted at the end.

**Entropy generation, checksum calculation and mnemonic conversion must therefore be performed while the system is offline.**

> **Note:** the script does not automatically modify the network configuration. It is the user's responsibility to verify that the system is actually disconnected before generating entropy.

### Usage model

```text
ONLINE
  │
  ├── Retrieve script from GitHub
  └── Download + verify BIP39 wordlist
          │
          ▼
      DISCONNECT NETWORK
          │
          ▼
OFFLINE
  │
  ├── Choose 1-10 dice
  ├── Enter dice results
  ├── Odd/even → 0/1
  ├── Von Neumann extractor
  ├── Generate 256 bits
  ├── SHA-256
  ├── Checksum
  ├── 24 groups of 11 bits
  └── BIP39 mnemonic
          │
          ▼
   Write backup on physical medium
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
5. enter the result of each die;
6. wait until 256 bits have been obtained;
7. write down the generated mnemonic.

For each die result:

```text
1 → 0
2 → 1
3 → 0
4 → 1
5 → 0
6 → 1
```

The bits are then processed in pairs:

```text
00 → discard
01 → 0
10 → 1
11 → discard
```

The program **cannot know in advance how many dice rolls will be required**.

If a round ends with one unmatched bit, that bit is preserved and used as the first bit of the next pair.

### Example

With 10 dice, up to 10 results are processed per round.

For example:

```text
ROUND 1
results → bits → pairs → output

3 6 1 4 5 2 2 2 3 6
0 1 0 1 0 1 1 1 0 1

01 → 0
01 → 0
01 → 0
11 → discard
01 → 0
```

An unmatched bit, if present, is preserved for the next round.

This example is illustrative only. The program continues until exactly 256 output bits have been obtained.

## BIP39 Conversion

After collecting 256 bits, the script calculates:

```text
ENTROPY  = 256 bits
SHA-256  = 256 bits
CHECKSUM = first 8 bits of SHA-256
```

The data is then concatenated:

```text
256 bits + 8 bits = 264 bits
```

The 264 bits are split into:

```text
24 × 11 bits
```

Each 11-bit group produces an index from:

```text
0 - 2047
```

The index selects the corresponding word from the English BIP39 wordlist.

## Verification

Before displaying the mnemonic, the script verifies:

* 256 bits of entropy
* 32 bytes
* valid SHA-256
* 8-bit checksum
* 264 total bits
* 24 groups of 11 bits
* 24 words
* reconstructed checksum

The final mnemonic is displayed only if all checks pass.

## Security

This project is intended for generating BIP39 seeds using physical entropy.

For real-world generation:

* use a trustworthy and preferably dedicated environment;
* manually verify that Tails is actually offline before entering dice results;
* use intact physical dice;
* do not reuse dice rolls or entropy from previous generations;
* do not photograph, copy or digitally store the mnemonic;
* write the mnemonic only on a physical backup medium;
* independently verify the result before transferring significant funds.

The Von Neumann extractor reduces bias between odd and even outcomes, but **it does not make a physical die random and does not eliminate correlations between rolls**.
