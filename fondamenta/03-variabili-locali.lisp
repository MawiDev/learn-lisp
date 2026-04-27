;; ============================================================
;;  LEZIONE 3 - Variabili locali (let, let*)
;; ============================================================
;;
;;  Nelle lezioni precedenti i parametri di 'defun' erano le uniche
;;  "variabili" a disposizione. Ma dentro al corpo di una funzione
;;  spesso vuoi DARE UN NOME a un risultato intermedio per:
;;    - evitare di ripetere un calcolo;
;;    - rendere il codice piu' leggibile.
;;  Per questo si usa LET.
;; ============================================================

;; ------------------------------------------------------------
;;  1. LET  -->  variabili locali "in parallelo"
;; ------------------------------------------------------------
;;  Sintassi:
;;     (let ((var1 valore1)
;;           (var2 valore2)
;;           ...)
;;        corpo)        ; var1, var2 esistono SOLO qui dentro
;;
;;  Attenzione alle DOPPIE parentesi:
;;     - una esterna che raggruppa TUTTE le coppie
;;     - una per OGNI coppia (nome valore)
;; ------------------------------------------------------------
(defun ipotenusa (a b)
  "Calcola l'ipotenusa di un triangolo rettangolo."
  (let ((a2 (* a a))
        (b2 (* b b)))
    (sqrt (+ a2 b2))))

(format t "ipotenusa(3,4) = ~a~%" (ipotenusa 3 4))

;; ------------------------------------------------------------
;;  2. Perche' "in parallelo"?
;; ------------------------------------------------------------
;;  In LET tutte le var vengono calcolate PRIMA di essere legate,
;;  quindi NON puoi riferirti a una var definita nello stesso let.
;;  Questo codice darebbe errore:
;;
;;     (let ((x 10)
;;           (y (+ x 1)))     ; ERRORE: x non e' ancora visibile qui
;;        ...)
;;
;;  Per avere le variabili "in sequenza" (ognuna vede le precedenti)
;;  si usa LET* (con l'asterisco):
;; ------------------------------------------------------------
(defun area-cerchio-e-volume-cilindro (raggio altezza)
  "Calcola area del cerchio di base e volume del cilindro."
  (let* ((area   (* pi raggio raggio))   ; pi e' una costante predefinita
         (volume (* area altezza)))      ; volume USA area: qui let* serve
    (format t "area   = ~a~%" area)
    (format t "volume = ~a~%" volume)
    volume))                              ; ritorna il volume

(area-cerchio-e-volume-cilindro 2 5)

;; ------------------------------------------------------------
;;  3. LET senza valore iniziale
;; ------------------------------------------------------------
;;  Se metti solo il nome, la variabile parte a NIL.
;;  Le due forme sono equivalenti:
;;     (let ((x))       ...)
;;     (let ((x nil))   ...)
;; ------------------------------------------------------------

;; ------------------------------------------------------------
;;  4. Riepilogo: LET vs LET*
;; ------------------------------------------------------------
;;     LET   -> tutte le var si "vedono" solo DOPO il let
;;              (utile quando sono indipendenti)
;;     LET*  -> ogni var vede le precedenti
;;              (utile quando una dipende dall'altra)
;; ------------------------------------------------------------
