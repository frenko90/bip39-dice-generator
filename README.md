🇬🇧 English version: [README.md](README.en.md)

# BIP39 DADI

Generatore di mnemonic BIP39 da 24 parole utilizzando dadi D6 come fonte di entropia.

## Descrizione

**BIP39 DADI** è uno script Bash progettato per generare una mnemonic BIP39 da 24 parole partendo esclusivamente dai risultati di uno o più dadi D6.

Lo script supporta da **1 a 10 dadi D6** e utilizza una semplice trasformazione binaria:

* risultato dispari → `0`
* risultato pari → `1`

Vengono raccolti esattamente **256 bit di entropia**. Successivamente lo script applica la procedura standard BIP39:

1. 256 bit di entropia
2. conversione in 32 byte
3. calcolo SHA-256 dell'entropia
4. estrazione degli 8 bit iniziali come checksum
5. concatenazione entropia + checksum → 264 bit
6. suddivisione in 24 gruppi da 11 bit
7. conversione degli indici nella wordlist BIP39 inglese
8. verifica finale del checksum

Il risultato è una **mnemonic BIP39 di 24 parole**.

## Requisiti

Lo script è pensato principalmente per essere eseguito su **Tails**, ma può essere eseguito anche su altri sistemi Unix-like compatibili con Bash.

Sono necessari:

* Bash
* `curl`
* `shasum`
* `awk`
* `sed`
* `sort`
* `uniq`
* `wc`
* uno o più dadi D6 fisici

## Installazione

Non è prevista una vera installazione.

Clona il repository:

```bash
git clone https://github.com/frenko90/bip39-dadi.git
cd bip39-dadi
```

Rendi eseguibile lo script:

```bash
chmod +x bip39-def.sh
```

Avvialo con:

```bash
./bip39-def.sh
```

In alternativa:

```bash
bash bip39-def.sh
```

## Connessione Internet e modalità offline

Lo script è progettato per essere utilizzato senza conservare permanentemente sul sistema né la wordlist BIP39 né altri dati temporanei.

È importante chiarire che **la connessione Internet è comunque necessaria per recuperare lo script da GitHub e, a ogni avvio, per scaricare la wordlist BIP39 utilizzata dal programma**. La wordlist viene salvata esclusivamente in una directory temporanea e viene eliminata al termine della procedura.

La procedura prevista è quindi:

1. Avviare lo script mentre il sistema dispone della connessione necessaria per recuperare lo script e la wordlist.
2. Lo script scarica la wordlist BIP39 e ne verifica:

   * SHA-256 atteso
   * numero di parole (2048)
   * assenza di duplicati
   * ordine alfabetico
   * prima e ultima parola della lista
3. Disconnettere il sistema dalla rete.
4. Confermare manualmente allo script che il sistema è offline.
5. Eseguire la generazione dei 256 bit utilizzando esclusivamente i risultati dei dadi.
6. Generare checksum, gruppi da 11 bit e mnemonic BIP39.
7. Annotare la mnemonic esclusivamente su un supporto fisico.
8. Al termine, i dati temporanei vengono eliminati.

**La generazione dell'entropia, il calcolo del checksum e la conversione in mnemonic devono quindi essere effettuati mentre il sistema è offline.**

> **Nota:** lo script non modifica automaticamente la configurazione di rete. È responsabilità dell'utente verificare che il sistema sia effettivamente disconnesso prima di procedere con la generazione dell'entropia.

### Modello di utilizzo

```text
ONLINE
  │
  ├── Recupero dello script da GitHub
  └── Download + verifica wordlist BIP39
          │
          ▼
      DISCONNETTI RETE
          │
          ▼
OFFLINE
  │
  ├── Inserimento risultati dei dadi
  ├── Generazione 256 bit
  ├── SHA-256
  ├── Checksum
  ├── 24 gruppi da 11 bit
  └── Mnemonic BIP39
          │
          ▼
   Annotazione su supporto fisico
          │
          ▼
   Eliminazione dati temporanei
```


## Utilizzo

Avviando lo script viene richiesto:

1. di scaricare e verificare la wordlist;
2. di disconnettere Tails dalla rete;
3. di confermare manualmente che Tails sia offline;
4. di scegliere il numero di dadi D6, da 1 a 10;
5. di inserire il risultato di ogni dado;
6. di annotare la mnemonic generata.

Per ogni risultato:

```text
1 → 0
2 → 1
3 → 0
4 → 1
5 → 0
6 → 1
```

Il programma continua fino a ottenere esattamente 256 bit.

Se il numero di dadi non divide esattamente 256, l'ultimo turno utilizza solamente il numero di dadi necessario a raggiungere i 256 bit.

### Esempio

Con 10 dadi vengono prodotti 10 bit per turno.

Sono necessari:

```text
25 turni completi = 250 bit
1 turno finale      = 6 bit
--------------------------------
Totale              = 256 bit
```

## Conversione BIP39

Dopo aver raccolto i 256 bit, lo script calcola:

```text
ENTROPIA = 256 bit
SHA-256  = 256 bit
CHECKSUM = primi 8 bit dello SHA-256
```

I dati vengono quindi concatenati:

```text
256 bit + 8 bit = 264 bit
```

I 264 bit vengono suddivisi in:

```text
24 × 11 bit
```

Ogni gruppo da 11 bit produce un indice compreso tra:

```text
0 - 2047
```

L'indice viene utilizzato per selezionare la corrispondente parola nella wordlist BIP39 inglese.

L'indice BIP39 parte da **0**. Poiché la prima riga del file della wordlist è la parola con indice `0`, lo script utilizza `INDEX + 1` per accedere correttamente alla riga tramite `sed`.

## Verifiche

Prima di mostrare la mnemonic, lo script verifica:

* 256 bit di entropia
* 32 byte
* SHA-256 valido
* checksum di 8 bit
* 264 bit complessivi
* 24 gruppi da 11 bit
* 24 parole
* checksum ricostruito

Solo se tutti i controlli vengono superati viene mostrata la mnemonic finale.

## Sicurezza

Questo progetto è destinato alla generazione di seed BIP39 tramite entropia fisica.

Per una generazione reale:

* utilizzare un ambiente affidabile e possibilmente dedicato;
* verificare manualmente che Tails sia realmente offline prima di inserire i risultati dei dadi;
* utilizzare dadi fisici affidabili;
* non fotografare o copiare la mnemonic;
* non salvarla in file digitali;
* non inserirla in siti web o servizi online;
* annotarla esclusivamente sul supporto fisico scelto;
* non condividere mai la mnemonic.

**Chiunque possieda la mnemonic può accedere ai fondi associati al wallet.**

Lo script non salva intenzionalmente la mnemonic in un file permanente. I dati temporanei vengono eliminati al termine della procedura. Tuttavia, nessuno script può garantire la cancellazione forense dei dati dalla memoria del sistema.

## Importante

Questo progetto non è un wallet e non effettua transazioni.

Genera esclusivamente una mnemonic conforme allo standard BIP39.

La sicurezza del seed dipende anche dall'ambiente operativo, dalla qualità dei dadi, dalla corretta esecuzione della procedura e dalla successiva conservazione della mnemonic.

## Standard e riferimenti

Il progetto utilizza la procedura definita da:

* BIP-39
* wordlist inglese BIP-39

La wordlist utilizzata è quella ufficiale contenuta nel repository Bitcoin BIPs.

## Licenza

Questo progetto è distribuito secondo i termini indicati nel file [LICENSE](LICENSE).

---

**BIP39 DADI**
Generazione di entropia BIP39 tramite dadi D6.

