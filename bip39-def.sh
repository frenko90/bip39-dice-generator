#!/usr/bin/env bash

set -euo pipefail
export LC_ALL=C

# ============================================================
# BIP39 DADI - GENERATORE OFFLINE
# ============================================================
#
# Generatore di mnemonic BIP39 da 24 parole
# utilizzando da 1 a 10 dadi D6.
#
# Estrazione dell'entropia:
#
#   Dispari = 0
#   Pari    = 1
#
# Von Neumann extractor:
#
#   00 -> SCARTA
#   01 -> 0
#   10 -> 1
#   11 -> SCARTA
#
# 256 bit di entropia
# SHA-256
# 8 bit checksum
# 264 bit
# 24 parole BIP39
#
# Nessun file permanente viene creato.
# La wordlist viene scaricata in una directory temporanea.
# ============================================================


# ============================================================
# CONFIGURAZIONE
# ============================================================

WORKDIR="$(mktemp -d)"

WORDLIST="$WORKDIR/english.txt"

WORDLIST_URL="https://raw.githubusercontent.com/bitcoin/bips/master/bip-0039/english.txt"

EXPECTED_WORDLIST_SHA256="2f5eed53a4727b4bf8880d8f3f199efc90e58503646d9ff8eff3a2ed3b24dbda"


# ============================================================
# CLEANUP
# ============================================================

cleanup() {

    unset BITS
    unset ENTROPY_HEX
    unset HASH_HEX
    unset HASH_BITS
    unset CHECKSUM
    unset FINAL_BITS
    unset RECONSTRUCTED_BITS
    unset RECONSTRUCTED_CHECKSUM
    unset MNEMONIC
    unset PENDING_BIT

    unset -a WORDS 2>/dev/null || true

    rm -rf "$WORKDIR" 2>/dev/null || true
}


trap cleanup EXIT INT TERM HUP


# ============================================================
# ERRORE
# ============================================================

fail() {

    echo
    echo "ERRORE: $*" >&2
    echo

    cleanup

    exit 1
}


# ============================================================
# PAUSA
# ============================================================

pause_screen() {

    echo

    read -r -p "Premi INVIO per continuare..."
}


# ============================================================
# HEX -> BYTE
# ============================================================

hex_to_bytes() {

    local hex="$1"
    local i

    for ((i=0; i<${#hex}; i+=2)); do

        printf '%b' "\\x${hex:i:2}"

    done
}


# ============================================================
# HEX -> BIT
# ============================================================

hex_to_bits() {

    local hex="$1"

    local i
    local n
    local b
    local out=""

    for ((i=0; i<${#hex}; i+=2)); do

        n=$((16#${hex:i:2}))

        for ((b=7; b>=0; b--)); do

            if (( n & (1 << b) )); then

                out+="1"

            else

                out+="0"

            fi

        done

    done

    printf '%s' "$out"
}


# ============================================================
# INTRODUZIONE
# ============================================================

clear

echo
echo "============================================================"
echo "             BIP39 - GENERAZIONE CON DADI"
echo "============================================================"
echo

echo "Questo programma genera 256 bit di entropia"
echo "utilizzando da 1 a 10 dadi D6."

echo

echo "Regola di conversione del dado:"
echo

echo "  risultato dispari = 0"
echo "  risultato pari    = 1"

echo

echo "I bit vengono elaborati con il Von Neumann extractor:"
echo

echo "  00 -> SCARTA"
echo "  01 -> 0"
echo "  10 -> 1"
echo "  11 -> SCARTA"

echo

echo "La procedura produrra' una mnemonic BIP39 di 24 parole."

echo

echo "IMPORTANTE:"
echo

echo "Prima di generare un seed reale, verificare manualmente"
echo "che Tails sia OFFLINE."

echo

echo "Lo script NON modifica la connessione di rete."

echo

echo "============================================================"
echo

read -r -p "Premi INVIO per iniziare..."


# ============================================================
# 1. WORDLIST
# ============================================================

clear

echo
echo "============================================================"
echo "1. DOWNLOAD E VERIFICA WORDLIST BIP39"
echo "============================================================"
echo

echo "Download della wordlist inglese..."
echo

curl -fsSL "$WORDLIST_URL" -o "$WORDLIST" || \
    fail "Impossibile scaricare la wordlist."

echo
echo "Wordlist scaricata."
echo


# ------------------------------------------------------------
# SHA-256 WORDLIST
# ------------------------------------------------------------

SHA256="$(
    shasum -a 256 "$WORDLIST" |
    awk '{print $1}'
)"

echo "SHA-256:"
echo
echo "$SHA256"
echo

if [[ "$SHA256" != "$EXPECTED_WORDLIST_SHA256" ]]; then

    fail "SHA-256 della wordlist non corrisponde al valore atteso."

fi

echo "SHA-256: PASS"


# ------------------------------------------------------------
# NUMERO PAROLE
# ------------------------------------------------------------

COUNT="$(
    wc -l < "$WORDLIST" |
    tr -d ' '
)"

if [[ "$COUNT" -ne 2048 ]]; then

    fail "La wordlist non contiene esattamente 2048 parole."

fi

echo "2048 parole: PASS"


# ------------------------------------------------------------
# DUPLICATI
# ------------------------------------------------------------

DUPLICATES="$(
    sort "$WORDLIST" |
    uniq -d
)"

if [[ -n "$DUPLICATES" ]]; then

    fail "Sono presenti parole duplicate."

fi

echo "Nessun duplicato: PASS"


# ------------------------------------------------------------
# ORDINE ALFABETICO
# ------------------------------------------------------------

SORTED="$(
    sort "$WORDLIST"
)"

ORIGINAL="$(
    cat "$WORDLIST"
)"

if [[ "$SORTED" != "$ORIGINAL" ]]; then

    fail "La wordlist non e' ordinata alfabeticamente."

fi

echo "Ordine alfabetico: PASS"


# ------------------------------------------------------------
# PRIMA E ULTIMA PAROLA
# ------------------------------------------------------------

FIRST_WORD="$(sed -n '1p' "$WORDLIST")"
LAST_WORD="$(sed -n '2048p' "$WORDLIST")"

echo
echo "Prima parola: $FIRST_WORD"
echo "Ultima parola: $LAST_WORD"
echo

if [[ "$FIRST_WORD" != "abandon" ]]; then

    fail "Prima parola inattesa."

fi

if [[ "$LAST_WORD" != "zoo" ]]; then

    fail "Ultima parola inattesa."

fi

echo "WORDLIST: PASS"


pause_screen


# ============================================================
# 2. CONTROLLO RETE
# ============================================================

clear

echo
echo "============================================================"
echo "2. CONTROLLO STATO OFFLINE"
echo "============================================================"
echo

echo "La wordlist e' stata verificata."

echo

echo "ADESSO:"

echo

echo "1. Disconnetti Tails dalla rete."
echo "2. Verifica che sia effettivamente OFFLINE."
echo "3. Torna qui."

echo

echo "Lo script non modifica automaticamente la rete."

echo

echo "============================================================"
echo

read -r -p \
    "Tails e' OFFLINE? Scrivi OFFLINE per continuare: " \
    NETWORK_STATUS

if [[ "$NETWORK_STATUS" != "OFFLINE" ]]; then

    fail "Procedura interrotta: stato offline non confermato."

fi

echo
echo "Modalita' offline confermata."
echo


# ============================================================
# 3. SCELTA NUMERO DADI
# ============================================================

clear

echo
echo "============================================================"
echo "3. SCELTA NUMERO DADI"
echo "============================================================"
echo

echo "Quanti dadi D6 utilizzi?"
echo

echo "Inserisci un numero da 1 a 10."
echo

while true; do

    read -r -p "Numero dadi: " DICE

    if [[ "$DICE" =~ ^([1-9]|10)$ ]]; then

        break

    fi

    echo
    echo "ERRORE: inserisci un valore da 1 a 10."
    echo

done


# ------------------------------------------------------------
# CONFERMA
# ------------------------------------------------------------

echo
echo "Dadi utilizzati: $DICE"

echo

echo "Metodo di estrazione:"
echo

echo "  dispari = 0"
echo "  pari    = 1"

echo

echo "Von Neumann:"
echo
echo "  00 -> SCARTA"
echo "  01 -> 0"
echo "  10 -> 1"
echo "  11 -> SCARTA"

echo

echo "Sono necessari 256 bit di entropia."

echo

echo "Il numero di lanci non e' predeterminabile."
echo

echo "============================================================"
echo

read -r -p \
    "Confermi? Scrivi SI per continuare: " \
    CONFIRM

if [[ "$CONFIRM" != "SI" ]]; then

    fail "Procedura annullata."

fi


# ============================================================
# 4. GENERAZIONE 256 BIT
# ============================================================

clear

echo
echo "============================================================"
echo "4. GENERAZIONE 256 BIT"
echo "============================================================"
echo

echo "Dadi utilizzati per turno: $DICE"

echo

echo "Conversione:"
echo "  dispari = 0"
echo "  pari    = 1"

echo

echo "Von Neumann:"
echo "  00 -> SCARTA"
echo "  01 -> 0"
echo "  10 -> 1"
echo "  11 -> SCARTA"

echo

echo "Inserisci il risultato di ogni dado."
echo "Sono accettati esclusivamente valori da 1 a 6."

echo

echo "La generazione terminera' automaticamente"
echo "quando saranno ottenuti 256 bit."

echo

echo "============================================================"
echo


# ------------------------------------------------------------
# VARIABILI
# ------------------------------------------------------------

BITS=""

PENDING_BIT=""

ROLL_NUMBER=0

TURN=0


# ============================================================
# CICLO PRINCIPALE
# ============================================================

while (( ${#BITS} < 256 )); do

    TURN=$((TURN + 1))

    echo
    echo "------------------------------------------------------------"
    echo "TURNO $TURN"
    echo "------------------------------------------------------------"
    echo

    TURN_RAW=""

    TURN_OUTPUT=""


    # ========================================================
    # LANCIO DEI DADI
    # ========================================================

    for ((DIE=1; DIE<=DICE; DIE++)); do

        # Se abbiamo gia' raggiunto 256 bit non chiediamo
        # ulteriori risultati.
        if (( ${#BITS} >= 256 )); then

            break

        fi


        # ----------------------------------------------------
        # INPUT DADO
        # ----------------------------------------------------

        while true; do

            read -r -p "Dado $DIE [1-6]: " RESULT

            if [[ "$RESULT" =~ ^[1-6]$ ]]; then

                break

            fi

            echo
            echo "ERRORE: inserisci un valore da 1 a 6."
            echo

        done


        ROLL_NUMBER=$((ROLL_NUMBER + 1))


        # ----------------------------------------------------
        # DADO -> BIT
        # ----------------------------------------------------

        if (( RESULT % 2 == 0 )); then

            BIT="1"

        else

            BIT="0"

        fi


        TURN_RAW+="$BIT"


        # ----------------------------------------------------
        # VON NEUMANN
        # ----------------------------------------------------

        printf "                 %s -> %s" \
            "$RESULT" \
            "$BIT"


        # Nessun bit pendente:
        # memorizziamo il primo bit della coppia.

        if [[ -z "$PENDING_BIT" ]]; then

            PENDING_BIT="$BIT"

            echo "  [in attesa]"


        else

            # ------------------------------------------------
            # COSTRUZIONE DELLA COPPIA
            # ------------------------------------------------

            PAIR="${PENDING_BIT}${BIT}"

            PENDING_BIT=""


            # ------------------------------------------------
            # ESTRAZIONE
            # ------------------------------------------------

            case "$PAIR" in

                01)

                    BITS+="0"

                    TURN_OUTPUT+="0"

                    echo "  -> 01 -> 0"

                    ;;


                10)

                    BITS+="1"

                    TURN_OUTPUT+="1"

                    echo "  -> 10 -> 1"

                    ;;


                00|11)

                    echo "  -> $PAIR -> SCARTA"

                    ;;


                *)

                    fail \
                        "Errore interno nel Von Neumann extractor."

                    ;;

            esac

        fi

    done


    # ========================================================
    # RIEPILOGO TURNO
    # ========================================================

    echo

    echo "Bit grezzi turno:    $TURN_RAW"

    echo "Bit estratti turno:  $TURN_OUTPUT"

    echo "Bit prodotti:        ${#BITS} / 256"


    if [[ -n "$PENDING_BIT" ]]; then

        echo "Bit in attesa:       $PENDING_BIT"

    else

        echo "Bit in attesa:       nessuno"

    fi

done


# ============================================================
# VERIFICA ENTROPIA
# ============================================================

echo

echo "============================================================"
echo "ENTROPIA GENERATA"
echo "============================================================"
echo

echo "$BITS"

echo

echo "Numero bit:      ${#BITS}"

echo "Numero lanci D6: $ROLL_NUMBER"

echo

if [[ ${#BITS} -ne 256 ]]; then

    fail \
        "Sono stati prodotti ${#BITS} bit invece di 256."

fi

echo "256 BIT: PASS"


# ============================================================
# 5. 256 BIT -> 32 BYTE
# ============================================================

echo
echo "============================================================"
echo "5. CONVERSIONE 256 BIT -> 32 BYTE"
echo "============================================================"
echo


ENTROPY_HEX=""


for ((i=0; i<256; i+=8)); do

    BYTE="${BITS:i:8}"

    VALUE=$((2#$BYTE))

    printf -v HEX "%02x" "$VALUE"

    ENTROPY_HEX+="$HEX"

done


echo "Entropia HEX:"
echo

echo "$ENTROPY_HEX"

echo

echo "Lunghezza HEX: ${#ENTROPY_HEX}"


if [[ ${#ENTROPY_HEX} -ne 64 ]]; then

    fail "Lunghezza HEX errata."

fi


echo
echo "32 BYTE: PASS"


# ============================================================
# 6. SHA-256
# ============================================================

echo
echo "============================================================"
echo "6. SHA-256 DELL'ENTROPIA"
echo "============================================================"
echo


HASH_HEX="$(
    hex_to_bytes "$ENTROPY_HEX" |
    shasum -a 256 |
    awk '{print $1}'
)"


echo "SHA-256:"
echo

echo "$HASH_HEX"


if [[ ${#HASH_HEX} -ne 64 ]]; then

    fail "SHA-256 non valido."

fi


HASH_BITS="$(hex_to_bits "$HASH_HEX")"


echo

echo "SHA-256 in binario:"
echo

echo "$HASH_BITS"


# ============================================================
# 7. CHECKSUM
# ============================================================

echo
echo "============================================================"
echo "7. CHECKSUM"
echo "============================================================"
echo


CHECKSUM="${HASH_BITS:0:8}"


echo "Primi 8 bit dello SHA-256:"
echo

echo "$CHECKSUM"

echo

echo "Lunghezza checksum: ${#CHECKSUM} bit"


if [[ ${#CHECKSUM} -ne 8 ]]; then

    fail "Checksum errato."

fi


echo

echo "CHECKSUM: PASS"


# ============================================================
# 8. ENTROPIA + CHECKSUM
# ============================================================

echo
echo "============================================================"
echo "8. ENTROPIA + CHECKSUM"
echo "============================================================"
echo


FINAL_BITS="${BITS}${CHECKSUM}"


echo

echo "264 bit:"
echo

echo "$FINAL_BITS"

echo

echo "Numero bit: ${#FINAL_BITS}"


if [[ ${#FINAL_BITS} -ne 264 ]]; then

    fail \
        "Sono presenti ${#FINAL_BITS} bit invece di 264."

fi


echo

echo "264 BIT: PASS"


# ============================================================
# 9. 24 GRUPPI DA 11 BIT
# ============================================================

echo
echo "============================================================"
echo "9. 24 GRUPPI DA 11 BIT"
echo "============================================================"
echo


WORDS=()

RECONSTRUCTED_BITS=""


for ((i=0; i<24; i++)); do

    GROUP="${FINAL_BITS:i*11:11}"

    INDEX=$((2#$GROUP))


    WORD="$(
        sed -n "$((INDEX + 1))p" "$WORDLIST"
    )"


    if [[ -z "$WORD" ]]; then

        fail \
            "Indice $INDEX non trovato nella wordlist."

    fi


    WORDS+=("$WORD")

    RECONSTRUCTED_BITS+="$GROUP"


    printf \
        "%02d. %s -> indice %4d -> %s\n" \
        "$((i + 1))" \
        "$GROUP" \
        "$INDEX" \
        "$WORD"

done


if [[ ${#WORDS[@]} -ne 24 ]]; then

    fail "Numero parole diverso da 24."

fi


echo

echo "24 PAROLE: PASS"


# ============================================================
# 10. VERIFICA CHECKSUM
# ============================================================

echo
echo "============================================================"
echo "10. VERIFICA CHECKSUM"
echo "============================================================"
echo


RECONSTRUCTED_CHECKSUM="${RECONSTRUCTED_BITS:256:8}"


echo "Checksum originale:"
echo

echo "$CHECKSUM"


echo

echo "Checksum ricostruito:"
echo

echo "$RECONSTRUCTED_CHECKSUM"


if [[ "$CHECKSUM" != "$RECONSTRUCTED_CHECKSUM" ]]; then

    fail "Checksum ricostruito diverso."

fi


echo

echo "CHECKSUM: PASS"


# ============================================================
# 11. MNEMONIC
# ============================================================

MNEMONIC="${WORDS[*]}"


echo
echo "============================================================"
echo "11. MNEMONIC BIP39"
echo "============================================================"
echo

echo "$MNEMONIC"

echo


# ============================================================
# 12. RISULTATO FINALE
# ============================================================

echo
echo "============================================================"
echo "12. RISULTATO FINALE"
echo "============================================================"
echo

echo "Wordlist:          PASS"
echo "256 bit:           PASS"
echo "32 byte:           PASS"
echo "SHA-256:           PASS"
echo "Checksum:          PASS"
echo "264 bit:           PASS"
echo "24 gruppi:         PASS"
echo "24 parole:         PASS"
echo "Checksum finale:   PASS"

echo

echo "Lanci D6 effettuati: $ROLL_NUMBER"

echo

echo "============================================================"
echo "              GENERAZIONE BIP39: PASS"
echo "============================================================"

echo

echo "IMPORTANTE:"
echo

echo "La mnemonic mostrata sopra e' il tuo segreto."

echo "Non copiarla in file, screenshot, appunti o servizi online."

echo

echo "Annotala esclusivamente sul supporto fisico che hai"
echo "predisposto."

echo

echo "Quando hai terminato, premi INVIO."

echo

read -r -p \
    "Premi INVIO per eliminare i dati temporanei..."


# ============================================================
# 13. PULIZIA
# ============================================================

clear

echo
echo "============================================================"
echo "13. PULIZIA"
echo "============================================================"
echo


cleanup


echo "Dati temporanei eliminati."

echo

echo "La sessione di generazione e' terminata."

echo

echo "============================================================"
echo
