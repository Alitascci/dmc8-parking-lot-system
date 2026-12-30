; ==========================================
; OTOPARK PROJESI - KAPI (TX) islemcisi
; Temel: Kitap 4.1.2 Handshake2A.mc8
; ==========================================
CTRLP    EQU 00h        ; OA: bit0 = Strobe
DATAP    EQU 01h        ; OB: arac sayisi (veri)
STATP    EQU 00h        ; IA: bit7 = BUSY
BUTONP   EQU 02h        ; IC: bit0 = GIRIS, bit1 = CIKIS
KAPASITE EQU 9          ; otopark kapasitesi

         ORG 0000h
         JP  START
         ORG 0100h

; ---- Hazirlik ----
START:   LD  SP,0FFFFh
         LD  A,0
         OUT (DATAP),A
         OUT (CTRLP),A
         LD  B,0          ; B = arac sayisi = 0
         CALL GONDER      ; acilista tabelaya 0 gonder

; ---- Ana dongu: butonlari yokla (POLLING) ----
ANA:     IN  A,(BUTONP)   ; butonlari oku
         BIT 0,A          ; GIRIS basili mi?
         JP  NZ,GIRIS
         BIT 1,A          ; CIKIS basili mi?
         JP  NZ,CIKIS
         JP  ANA          ; hicbiri degil -> tekrar sor

GIRIS:   LD  A,B
         CP  KAPASITE     ; otopark dolu mu?
         JP  Z,BIRAK      ; doluysa sayma
         INC B            ; arac sayisi +1
         JP  BIRAK

CIKIS:   LD  A,B
         CP  0            ; otopark bos mu?
         JP  Z,BIRAK      ; bossa azaltma
         DEC B            ; arac sayisi -1

; ---- Butonun birakilmasini bekle ----
BIRAK:   IN  A,(BUTONP)
         AND 00000011b    ; sadece bit0 ve bit1'e bak
         JP  NZ,BIRAK     ; hala basiliysa bekle
         CALL GONDER      ; yeni sayiyi tabelaya gonder
         JP  ANA

; ---- Handshake ile gonder (kitaptan uyarlandi) ----
GONDER:  IN  A,(STATP)    ; BUSY oku
         BIT 7,A
         JP  NZ,GONDER    ; RX mesgulse bekle
         LD  A,B
         OUT (DATAP),A    ; veriyi koy
         LD  A,00000001b
         OUT (CTRLP),A    ; Strobe = 1 "Hazir!"
         CALL PTIME
         LD  A,0
         OUT (CTRLP),A    ; Strobe = 0
         RET

; ---- 0.5 ms bekleme (kitaptan aynen) ----
PTIME:   LD  C,142
PLOOP:   PUSH BC
         POP  BC
         DEC  C
         JP   NZ,PLOOP
         RET
