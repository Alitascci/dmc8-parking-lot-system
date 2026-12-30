; ==========================================
; OTOPARK PROJESI - TABELA (RX) islemcisi
; Temel: Kitap 4.1.2 Handshake2B.mc8
; ==========================================
STROBP   EQU 00h        ; IA: bit0 = Strobe (KAPI'dan)
DATAP    EQU 01h        ; IB: arac sayisi (veri)
OUTP     EQU 00h        ; OA: gelen veri (OUT LED'leri)
BUSYP    EQU 01h        ; OB: bit0 = BUSY (KAPI'ya)
GOSTP    EQU 02h        ; OC: BOS_YER gostergesi
LEDP     EQU 03h        ; OD: bit0 = DOLU LED'i
KAPASITE EQU 9

         ORG 0000h
         JP  START
         ORG 0100h

; ---- Hazirlik ----
START:   LD  SP,0FFFFh
         LD  A,0
         OUT (BUSYP),A    ; BUSY = 0 (hazirim)
         OUT (OUTP),A
         OUT (LEDP),A     ; DOLU LED sonuk
         LD  A,KAPASITE
         OUT (GOSTP),A    ; acilista 9 goster

; ---- Strobe gelene kadar bekle (POLLING) ----
BEKLE:   IN  A,(STROBP)
         BIT 0,A
         JP  Z,BEKLE      ; Strobe = 0 ise bekle

; ---- Veriyi al ----
         IN  A,(DATAP)    ; arac sayisini oku
         LD  B,A          ; B = arac sayisi
         LD  A,00000001b
         OUT (BUSYP),A    ; BUSY = 1 "Aldim!"
         LD  A,B
         OUT (OUTP),A     ; gelen veriyi LED'lerde goster

; ---- Bos yer = 9 - arac ----
         LD  A,KAPASITE
         SUB B            ; A = 9 - B
         OUT (GOSTP),A    ; gostergeye yaz

; ---- DOLU LED kontrolu ----
         CP  0            ; bos yer 0 mi?
         JP  NZ,LEDSON
         LD  A,1
         OUT (LEDP),A     ; DOLU LED yak
         JP  BITTI
LEDSON:  LD  A,0
         OUT (LEDP),A     ; DOLU LED sondur

; ---- Strobe'un inmesini bekle, sonra BUSY = 0 ----
BITTI:   IN  A,(STROBP)
         BIT 0,A
         JP  NZ,BITTI
         LD  A,0
         OUT (BUSYP),A    ; BUSY = 0 "Yeni veriye hazirim"
         JP  BEKLE
