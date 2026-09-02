🇬🇧 English version: [README.md](README.en.md)

# BIP39 DADI

Generatore di mnemonic BIP39 da 24 parole utilizzando dadi D6 come fonte di entropia.

## Descrizione

**BIP39 DADI** è uno script Bash progettato per generare una mnemonic BIP39 da 24 parole partendo dai risultati di uno o più dadi D6.

Lo script supporta da **1 a 10 dadi D6**.

Per trasformare i risultati dei dadi in bit viene utilizzato il **Von Neumann extractor**.

La prima trasformazione è:

```text
1, 3, 5 → 0
2, 4, 6 → 1
```

I bit vengono poi elaborati a coppie:

```text
00 → scarta
01 → 0
10 → 1
11 → scarta
```

Le coppie `00` e `11` vengono quindi eliminate, mentre `01` e `10` producono rispettivamente `0` e `1`.

Questo metodo consente di ottenere una sequenza di bit uniforme senza dover conoscere in anticipo l'eventuale bias tra risultati pari e dispari del dado, assumendo che i lanci siano indipendenti e che la distribuzione del dado rimanga stabile.

Lo script continua a raccogliere e processare risultati fino a ottenere esattamente **256 bit di entropia**.

Successivamente applica la procedura standard BIP39:

1. 256 bit di entropia
2. conversione in 32 byte
3. calcolo SHA-256 dell'entropia
4. estrazione degli 8 bit iniziali come checksum
5. concatenazione entropia + checksum → 264 bit
6. suddivisione in 24 gruppi da 11 bit
7. conversione degli indici nella wordlist BIP39 inglese
8. verifica finale del checksum

Il risultato è una **mnemonic BIP39 di 24 parole**.

## Perché Von Neumann?

Un normale D6 può non essere perfettamente bilanciato. Non è realistico assumere che l'utente possa conoscere con certezza la distribuzione reale di un dado fisico.

Con la semplice trasformazione:

```text
dispari → 0
pari    → 1
```

un eventuale squilibrio tra risultati pari e dispari si trasferirebbe direttamente nei bit prodotti.

Il Von Neumann extractor elimina questo specifico bias:

```text
01 → 0
10 → 1

00 → scarta
11 → scarta
```

Se la probabilità di ottenere `0` è `p` e quella di ottenere `1` è `1-p`, infatti:

```text
P(01) = p(1-p)
P(10) = (1-p)p
```

Le due probabilità sono identiche.

Il metodo non richiede quindi che `p = 0,5`.

### Assunzione importante

Il Von Neumann extractor non corregge eventuali correlazioni tra i lanci.

La procedura presuppone che i risultati dei lanci siano indipendenti e che la distribuzione della sorgente non cambi in modo significativo durante la generazione.

## Efficienza

Il prezzo della maggiore robustezza al bias è una minore efficienza.

Con una sorgente perfettamente bilanciata:

```text
00 → 25% → scarta
01 → 25% → 0
10 → 25% → 1
11 → 25% → scarta
```

In media viene quindi prodotto:

```text
1 bit ogni 2 lanci
```

Per questo il numero di lanci necessari per ottenere 256 bit **non è predeterminabile**.

Con 10 dadi il programma continua comunque a usare fino a 10 risultati per turno, mantenendo anche l'eventuale bit rimasto in attesa tra un turno e il successivo.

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
git clone https://github.com/frenko90/bip39-dice-generator.git
cd bip39-dice-generator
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

Lo script è progettato per essere utilizzato senza conservare permanentemente sul sistema la wordlist BIP39 né altri dati temporanei.

È importante chiarire che **la connessione Internet è comunque necessaria per recuperare lo script da GitHub e, a ogni avvio, per scaricare la wordlist BIP39 utilizzata dal programma**.

La wordlist viene salvata esclusivamente in una directory temporanea e viene eliminata al termine della procedura.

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
5. Scegliere da 1 a 10 dadi D6.
6. Inserire i risultati dei dadi.
7. Lo script applica il Von Neumann extractor e continua fino a ottenere 256 bit.
8. Generare checksum, gruppi da 11 bit e mnemonic BIP39.
9. Annotare la mnemonic esclusivamente su un supporto fisico.
10. Al termine, i dati temporanei vengono eliminati.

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
  ├── Scelta 1-10 dadi
  ├── Inserimento risultati dei dadi
  ├── Dispari/pari → 0/1
  ├── Von Neumann extractor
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
6. di attendere che il programma raggiunga 256 bit;
7. di annotare la mnemonic generata.

Per ogni risultato:

```text
1 → 0
2 → 1
3 → 0
4 → 1
5 → 0
6 → 1
```

I bit vengono poi elaborati a coppie:

```text
00 → scarta
01 → 0
10 → 1
11 → scarta
```

Il programma **non conosce in anticipo il numero di lanci necessari**.

Se un turno termina con un solo bit non ancora accoppiato, quel bit viene conservato e utilizzato come primo bit della coppia successiva.

### Esempio

Con 10 dadi vengono elaborati fino a 10 risultati per turno.

Il programma potrebbe produrre, per esempio:

```text
TURNO 1
risultati → bit → coppie → output

3 6 1 4 5 2 2 2 3 6
0 1 0 1 0 1 1 1 0 1

01 → 0
01 → 0
01 → 0
11 → scarta
01 → 0
```

Il bit eventualmente rimasto in attesa viene mantenuto per il turno successivo.

L'esempio è puramente illustrativo: il programma deve continuare fino a ottenere esattamente 256 bit.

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
* utilizzare dadi fisici integri;
* evitare di riutilizzare i dadi o i risultati durante generazioni successive;
* non fotografare, copiare o salvare la mnemonic in formato digitale;
* annotare la mnemonic esclusivamente su un supporto fisico;
* verificare indipendentemente il risultato prima di trasferire fondi significativi.

Il Von Neumann extractor riduce il problema del bias tra risultati pari e dispari, ma **non rende un dado fisicamente casuale né elimina eventuali correlazioni tra i lanci**.

## Licenza

Il progetto è distribuito secondo i termini indicati nel repository.
