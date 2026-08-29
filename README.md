🇬🇧 English version: [README.md](README.en.md)

# BIP39 Dice Generator

Generatore di mnemonic BIP39 da 24 parole utilizzando dadi D6 come fonte di entropia.

Il progetto è pensato per essere utilizzato in un ambiente offline, ad esempio [Tails](https://tails.net/), durante la generazione effettiva della mnemonic.

## Caratteristiche

* Supporto da 1 a 10 dadi D6.
* Conversione dei risultati dei dadi in bit:

  * risultato dispari → `0`
  * risultato pari → `1`
* Generazione di esattamente 256 bit di entropia.
* Conversione dell'entropia in 32 byte.
* Calcolo dello SHA-256 dell'entropia.
* Generazione degli 8 bit di checksum BIP39.
* Creazione dei 264 bit complessivi.
* Suddivisione in 24 gruppi da 11 bit.
* Conversione degli indici nella wordlist BIP39 inglese.
* Verifica della wordlist tramite SHA-256.
* Verifica del numero di parole e dell'assenza di duplicati.
* Verifica dell'ordine alfabetico della wordlist.
* Verifica finale del checksum.
* Nessun file permanente contenente entropia, checksum o mnemonic viene creato dallo script.

## Requisiti

Lo script è pensato per sistemi Unix-like con:

* Bash
* `curl`
* `shasum`
* `awk`
* `sed`
* `sort`
* `uniq`

È possibile eseguirlo su macOS e su distribuzioni Linux.

## Installazione

Clonare il repository:

```bash
git clone https://github.com/TUO-USERNAME/bip39-dice-generator.git
cd bip39-dice-generator
```

Rendere eseguibile lo script:

```bash
chmod +x bip39-dice-generator.sh
```

Avviarlo:

```bash
./bip39-dice-generator.sh
```

## Connessione Internet

La connessione Internet è necessaria **a ogni avvio dello script**.

Lo script scarica la wordlist ufficiale BIP39 inglese direttamente dal repository Bitcoin BIPs:

```text
https://raw.githubusercontent.com/bitcoin/bips/master/bip-0039/english.txt
```

La wordlist viene salvata esclusivamente all'interno di una directory temporanea creata con `mktemp`.

Prima di essere utilizzata, la wordlist viene verificata tramite SHA-256 e vengono controllati:

* presenza di esattamente 2048 parole;
* assenza di duplicati;
* ordine alfabetico;
* prima parola `abandon`;
* ultima parola `zoo`.

Al termine dell'esecuzione, la directory temporanea viene eliminata.

## Procedura di generazione

### 1. Preparazione

Per una generazione reale è consigliato utilizzare un sistema operativo avviato da supporto esterno e destinato all'uso offline, come Tails.

La connessione Internet viene utilizzata inizialmente esclusivamente per scaricare e verificare la wordlist.

Successivamente lo script richiede esplicitamente la conferma:

```text
Tails e' OFFLINE? Scrivi OFFLINE per continuare:
```

Lo script **non disabilita automaticamente la rete**.

### 2. Scelta dei dadi

È possibile utilizzare da 1 a 10 dadi D6.

Ogni risultato produce un singolo bit:

```text
1 → 0
2 → 1
3 → 0
4 → 1
5 → 0
6 → 1
```

I dadi vengono utilizzati fino a ottenere esattamente 256 bit.

Quando 256 non è divisibile per il numero di dadi utilizzati, nell'ultimo turno vengono utilizzati solamente i dadi necessari.

### 3. Entropia

I 256 bit prodotti vengono mostrati e convertiti in 32 byte esadecimali.

Successivamente viene calcolato:

```text
SHA-256(entropia)
```

### 4. Checksum BIP39

Per una mnemonic BIP39 con 256 bit di entropia, il checksum è costituito dai primi 8 bit dello SHA-256:

```text
ENTROPY = 256 bit
CHECKSUM = 8 bit
TOTALE = 264 bit
```

### 5. Conversione in parole

I 264 bit vengono suddivisi in:

```text
24 × 11 bit
```

Ogni gruppo di 11 bit produce un indice compreso tra:

```text
0 - 2047
```

L'indice viene utilizzato per selezionare la parola corrispondente nella wordlist BIP39.

La numerazione utilizzata dallo script è:

```text
indice 0    → prima parola
indice 2047 → ultima parola
```

### 6. Verifica

Prima di terminare, lo script verifica:

* 256 bit di entropia;
* 32 byte;
* SHA-256;
* 8 bit di checksum;
* 264 bit complessivi;
* 24 gruppi da 11 bit;
* 24 parole;
* checksum finale.

Solo se tutti i controlli vengono superati viene mostrata la mnemonic.

## Sicurezza

**Questo progetto è uno strumento per la generazione di entropia e mnemonic BIP39. Non è un hardware wallet.**

La sicurezza della mnemonic dipende dall'intera procedura, inclusi:

* qualità e casualità dei dadi;
* corretto utilizzo dei dadi;
* ambiente utilizzato;
* sicurezza del sistema operativo;
* assenza di malware;
* corretta gestione e conservazione della mnemonic.

Per una generazione reale:

1. utilizzare dadi fisici;
2. utilizzare un ambiente offline affidabile;
3. verificare che la macchina sia realmente offline;
4. non fotografare la mnemonic;
5. non copiarla negli appunti;
6. non salvarla in file digitali;
7. non inserirla in siti web;
8. non inserirla in servizi cloud;
9. conservarla esclusivamente su un supporto fisico sicuro.

**Non utilizzare una mnemonic generata durante una fase di test per conservare fondi reali.**

## Test

Il progetto include una procedura di test che permette di verificare il funzionamento dello script senza utilizzare dadi reali.

Il test verifica separatamente le configurazioni da 1 a 10 dadi e controlla l'intera pipeline BIP39.

## Disclaimer

Questo software viene fornito a scopo educativo e sperimentale.

L'autore non garantisce l'assenza di vulnerabilità, errori o problemi derivanti dall'ambiente di esecuzione.

L'utilizzatore è l'unico responsabile della sicurezza della propria mnemonic e degli eventuali fondi associati.

## Licenza

Questo progetto è distribuito con licenza MIT. Consultare il file [LICENSE](LICENSE) per il testo completo.
