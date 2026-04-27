;; ============================================================
;;  LEZIONE 7 - Input / Output: FORMAT e READ
;; ============================================================
;;
;;  In questa lezione approfondiamo FORMAT (che hai gia' visto)
;;  e impariamo a leggere dati dall'utente.
;; ============================================================


;; ------------------------------------------------------------
;;  1. FORMAT: struttura
;; ------------------------------------------------------------
;;     (format DESTINAZIONE "stringa di controllo" arg1 arg2 ...)
;;
;;     DESTINAZIONE:
;;        t    -> stdout (schermo)
;;        nil  -> NON stampa, RITORNA la stringa formattata
;;        una stringa-stream, un file stream, ecc.
;; ------------------------------------------------------------
(format t "stampo su schermo~%")
(let ((s (format nil "sono una stringa ~a" 42)))
  (format t "ho costruito: ~s~%" s))


;; ------------------------------------------------------------
;;  2. Le direttive piu' utili
;; ------------------------------------------------------------
;;     ~a   -> stampa "umanamente" (aesthetic):   ciao
;;     ~s   -> stampa "leggibile" (standard):    "ciao"
;;     ~d   -> intero decimale
;;     ~f   -> numero in virgola mobile
;;     ~,2f -> virgola mobile con 2 decimali
;;     ~%   -> newline
;;     ~~   -> una tilde letterale
;;     ~t   -> tabulazione
;;     ~r   -> numero in parole ("quarantadue" in inglese)
;;     ~:d  -> numero con separatori (1,234,567)
;; ------------------------------------------------------------
(format t "~a vs ~s~%" "ciao" "ciao")       ; ciao vs "ciao"
(format t "pi ~~ ~,4f~%" pi)                ; pi ~ 3.1416
(format t "grandi numeri: ~:d~%" 1234567)   ; 1,234,567
(format t "in parole (EN): ~r~%" 42)        ; forty-two


;; ------------------------------------------------------------
;;  3. Direttive di controllo di flusso dentro FORMAT
;; ------------------------------------------------------------
;;  Si', FORMAT ha un mini-linguaggio con if e loop dentro.
;;
;;     ~{ ... ~}   -> itera sugli elementi di una lista
;;     ~^          -> esci dal ciclo se non ci sono piu' elementi
;;     ~[ ... ~;... ~]  -> scelta condizionale
;;     ~:*         -> "torna indietro" di un argomento
;; ------------------------------------------------------------
(format t "numeri: ~{~a~^, ~}~%" '(1 2 3 4 5))
;;  produce: numeri: 1, 2, 3, 4, 5

(defun plurale (n)
  (format nil "~d gatt~:*~[i~;o~:;i~]" n))
;;  ~:* torna indietro di 1 argomento (n), poi ~[..;..;..] sceglie
;;  in base al valore: 0->"i", 1->"o", altro->"i"
(format t "~a~%" (plurale 0))   ; 0 gatti
(format t "~a~%" (plurale 1))   ; 1 gatto
(format t "~a~%" (plurale 5))   ; 5 gatti


;; ------------------------------------------------------------
;;  4. Altri modi di stampare
;; ------------------------------------------------------------
;;     (print x)      stampa ~s con newline PRIMA e spazio dopo
;;     (princ x)      stampa ~a senza newline
;;     (terpri)       stampa un newline
;;     (write x)      come print ma piu' configurabile
;;
;;  In pratica nei programmi reali si usa quasi sempre FORMAT.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  5. Leggere input dall'utente
;; ------------------------------------------------------------
;;     (read)          legge UN s-expression dallo stdin
;;                     (quindi 42, "ciao", (1 2 3), foo... tutto valido)
;;     (read-line)     legge una RIGA come stringa
;;
;;  Attenzione: (read) valuta il tipo letterale: se l'utente
;;  scrive  42   ottieni il numero 42, se scrive  "42"
;;  ottieni la stringa "42".
;; ------------------------------------------------------------

(defun chiedi-eta ()
  "Chiede l'eta' e risponde."
  (format t "Quanti anni hai? ")
  (finish-output)                     ; forza la stampa prima di leggere
  (let ((eta (read)))
    (if (>= eta 18)
        (format t "Sei maggiorenne.~%")
        (format t "Sei minorenne.~%"))))

;;  Decommenta per provare:
;;  (chiedi-eta)


;; ------------------------------------------------------------
;;  6. Esercizi
;; ------------------------------------------------------------

;; --- Esercizio 7.1: tabellina con FORMAT ---------------------
(defun tabellina (n)
  (dotimes (i 10)
    (format t "~2d x ~2d = ~3d~%" n (1+ i) (* n (1+ i)))))
;;     ~2d = intero in 2 caratteri (allineato a destra)

(tabellina 7)


;; --- Esercizio 7.2: saluto con read-line ---------------------
(defun saluta-input ()
  (format t "Come ti chiami? ")
  (finish-output)
  (let ((nome (read-line)))
    (format t "Ciao, ~a! Benvenuto.~%" nome)))

;;  Decommenta per provare:
;;  (saluta-input)


;; ------------------------------------------------------------
;;  7. Piccola nota sul REPL
;; ------------------------------------------------------------
;;  Quando lavori nel REPL (Read-Eval-Print Loop) di SBCL o CCL,
;;  ogni espressione che valuti viene GIA' stampata dal prompt.
;;  Quindi spesso in interattivo non ti serve format: il REPL
;;  stampa il valore di ritorno per te. Format serve quando vuoi
;;  il controllo ESATTO del formato (es: tabelle, report).
;; ------------------------------------------------------------
