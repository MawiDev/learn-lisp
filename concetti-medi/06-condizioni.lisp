;; ============================================================
;;  MEDIO 6 - Condizioni e gestione errori
;; ============================================================
;;
;;  Common Lisp ha uno dei sistemi di errore piu' potenti in
;;  circolazione: il "CONDITION SYSTEM".
;;
;;  Differenza con try/catch classico:
;;     - una CONDIZIONE viene SEGNALATA  (signal / error)
;;     - un gestore puo' decidere se RIPRENDERE il programma
;;       (restart) senza dover srotolare tutto lo stack.
;;     - puoi avere molti restart associati a un punto.
;;
;;  In questa lezione vediamo:
;;     - handler-case (il familiare try/catch)
;;     - handler-bind
;;     - define-condition
;;     - accenno a restart-case.
;; ============================================================


;; ------------------------------------------------------------
;;  1. SEGNALARE un errore
;; ------------------------------------------------------------
;;     (error "messaggio ~a" 42)          crea un SIMPLE-ERROR
;;     (error 'mia-condizione :slot ...)  crea una condizione tipata
;;
;;  Se non c'e' nessun handler, finisci nel debugger.
;; ------------------------------------------------------------
(defun dividi (a b)
  (if (zerop b)
      (error "divisione per zero: ~a/~a" a b)
      (/ a b)))

;;  (dividi 10 0)  ; darebbe errore se chiamata


;; ------------------------------------------------------------
;;  2. HANDLER-CASE: "try/catch" classico
;; ------------------------------------------------------------
;;     (handler-case EXPR
;;        (TIPO1 (var) ...handler...)
;;        (TIPO2 (var) ...handler...))
;;
;;  Se EXPR segnala un errore di tipo TIPOk, esegui il
;;  relativo handler e USCI da handler-case con il suo valore.
;;  Lo stack viene srotolato.
;; ------------------------------------------------------------
(defun dividi-sicuro (a b)
  (handler-case (dividi a b)
    (error (c)
      (format t "[intercettato: ~a]~%" c)
      :errore)))

(format t "10/2 = ~a~%" (dividi-sicuro 10 2))
(format t "10/0 = ~a~%" (dividi-sicuro 10 0))


;; ------------------------------------------------------------
;;  3. DEFINIRE una condizione tua
;; ------------------------------------------------------------
;;  DEFINE-CONDITION e' come DEFCLASS ma per le condizioni.
;;  Le condizioni ereditano da CONDITION (o WARNING, ERROR, ...).
;; ------------------------------------------------------------
(define-condition saldo-insufficiente (error)
  ((richiesto :initarg :richiesto :reader richiesto)
   (saldo     :initarg :saldo     :reader saldo))
  (:report (lambda (c stream)
             (format stream "Saldo insufficiente: richiesti ~a, disponibili ~a"
                     (richiesto c) (saldo c)))))

(defun preleva (conto importo)
  (when (> importo conto)
    (error 'saldo-insufficiente :richiesto importo :saldo conto))
  (- conto importo))

(handler-case (preleva 100 200)
  (saldo-insufficiente (c)
    (format t "[!] mancano ~a~%" (- (richiesto c) (saldo c)))))


;; ------------------------------------------------------------
;;  4. HANDLER-BIND: reagire SENZA srotolare lo stack
;; ------------------------------------------------------------
;;  HANDLER-CASE esce dalla chiamata. HANDLER-BIND invece
;;  installa un handler che puo' esaminare la condizione e
;;  DECIDERE cosa fare: o gestire (con un restart) o rilanciare.
;;
;;  Con i restart, riesci a "riparare" il problema DAL PUNTO
;;  in cui e' stato segnalato, senza riavviare tutto.
;; ------------------------------------------------------------
(defun preleva/con-restart (conto importo)
  (restart-case
      (if (> importo conto)
          (error 'saldo-insufficiente :richiesto importo :saldo conto)
          (- conto importo))
    (usa-saldo ()
      :report "Preleva tutto quello che c'e'."
      0)                                   ; il conto va a 0
    (preleva-niente ()
      :report "Annulla il prelievo."
      conto)))

(defvar *risultato*
  (handler-bind ((saldo-insufficiente
                   (lambda (c)
                     (declare (ignore c))
                     ;;  scelgo automaticamente "usa-saldo"
                     (invoke-restart 'usa-saldo))))
    (preleva/con-restart 100 200)))

(format t "dopo restart: conto = ~a~%" *risultato*)


;; ------------------------------------------------------------
;;  5. IGNORE-ERRORS: "chi se ne frega"
;; ------------------------------------------------------------
;;  Scorciatoia: se qualcosa va storto, ritorna NIL e la condizione
;;  come secondo valore.  Utile per codice "usa e getta".
;; ------------------------------------------------------------
(multiple-value-bind (v c) (ignore-errors (dividi 1 0))
  (format t "v=~a  c=~a~%" v c))


;; ------------------------------------------------------------
;;  6. Perche' il condition system e' speciale
;; ------------------------------------------------------------
;;  Immagina un parser che trova una riga malformata in un CSV
;;  di 10 milioni di righe. In un linguaggio tradizionale hai
;;  due scelte:
;;     a) usare eccezioni -> butti tutto il lavoro fin qui;
;;     b) loggare e continuare -> il chiamante non sa cosa e' successo.
;;
;;  In CL: il parser SEGNALA una condizione, il chiamante
;;  (handler-bind) sceglie un restart: "skippa la riga", "usa
;;  default", "chiedi all'utente". Il parser non deve neanche
;;  sapere cosa voglia fare il chiamante -> separa POLICY da
;;  MECCANISMO.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  7. Esercizi
;; ------------------------------------------------------------

;; --- Es. 6.1: leggi-intero -----------------------------------
;;  Legge un intero da stringa; se non e' valido, segnala un
;;  errore tipizzato invece di far crashare parse-integer.
(define-condition input-invalido (error)
  ((testo :initarg :testo :reader testo))
  (:report (lambda (c s)
             (format s "'~a' non e' un intero" (testo c)))))

(defun leggi-intero (s)
  (handler-case (parse-integer s)
    (error ()
      (error 'input-invalido :testo s))))

(handler-case (leggi-intero "42x")
  (input-invalido (c) (format t "[!] ~a~%" c)))


;; --- Es. 6.2: retry con restart ------------------------------
;;  Funzione che prova a leggere un intero e offre il restart
;;  'riprova con un nuovo valore.
(defun leggi-intero/retry (s)
  (loop
    (restart-case
        (return (handler-case (parse-integer s)
                  (error () (error 'input-invalido :testo s))))
      (riprova (nuovo)
        :report "Usa un altro testo."
        :interactive (lambda () (list (read-line)))
        (setf s nuovo)))))

;;  Uso: puoi chiamarlo e scegliere "riprova" dal debugger.
