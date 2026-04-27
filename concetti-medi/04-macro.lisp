;; ============================================================
;;  MEDIO 4 - Macro: il super-potere di Lisp
;; ============================================================
;;
;;  Una FUNZIONE riceve VALORI e restituisce un valore.
;;  Una MACRO    riceve CODICE   e restituisce CODICE,
;;               poi Lisp valuta il codice generato.
;;
;;  Le macro ti permettono di ESTENDERE il linguaggio.
;;  Infatti costrutti come  if, when, cond, loop, defstruct ...
;;  in Common Lisp sono tutti macro.
;;
;;  Regola pratica:
;;     - se vuoi solo calcolare un valore  -> funzione
;;     - se vuoi CONTROLLARE la valutazione (non valutare tutto,
;;       o valutare cose in ordini diversi, o creare nuove
;;       strutture sintattiche) -> macro.
;; ============================================================


;; ------------------------------------------------------------
;;  1. Prima macro: MY-WHEN
;; ------------------------------------------------------------
;;  Ricreo WHEN da zero per capire come funzionano le macro.
;;
;;     (my-when test corpo...)  deve espandersi in
;;     (if test (progn corpo...) nil)
;;
;;  Sintassi di DEFMACRO:
;;     (defmacro nome (parametri)
;;        "docstring"
;;        codice-che-RESTITUISCE la forma espansa)
;;
;;  Il ` (backquote) e' come ' ma permette di "unquote" con , e ,@ :
;;     ,x    ->  inserisci il valore di x
;;     ,@x   ->  inserisci gli elementi della lista x (splicing)
;; ------------------------------------------------------------
(defmacro my-when (test &body corpo)
  `(if ,test
       (progn ,@corpo)
       nil))

(my-when (> 5 3)
  (format t "cinque e' maggiore di tre~%")
  (format t "questo e' il secondo effetto~%"))

;;  Per vedere in cosa si espande:
(format t "~%espansione:~%~s~%~%"
        (macroexpand-1 '(my-when (> 5 3) (a) (b))))


;; ------------------------------------------------------------
;;  2. Trabocchetto classico: doppia valutazione
;; ------------------------------------------------------------
;;  Ingenua macro "raddoppia" che RESTITUISCE il quadrato:
(defmacro square-naive (x)
  `(* ,x ,x))

;;  Problema: se ,x ha EFFETTI COLLATERALI, vengono eseguiti 2 volte!
(let ((n 0))
  (defun incrementa () (incf n) n)
  (format t "square-naive (incrementa) = ~a~%" (square-naive (incrementa)))
  (format t "n finisce a ~a~%" n))        ; 2, non 1!

;;  Soluzione: legare il valore UNA VOLTA SOLA con let+gensym.
;;  GENSYM crea un simbolo unico, per non "collidere" con nomi
;;  dell'utente.
(defmacro square (x)
  (let ((g (gensym "X-")))
    `(let ((,g ,x))
       (* ,g ,g))))

(let ((n 0))
  (defun incrementa () (incf n) n)
  (format t "square (incrementa) = ~a~%" (square (incrementa)))
  (format t "n finisce a ~a~%" n))        ; 1


;; ------------------------------------------------------------
;;  3. Macro di controllo di flusso: UNLESS-NIL
;; ------------------------------------------------------------
;;  Esempio realistico: "esegui il corpo solo se la variabile
;;  NON e' nil, e fai si' che il suo valore sia disponibile come 'it'."
;;  (E' il famoso "anaphoric AWHEN" di Paul Graham.)
;; ------------------------------------------------------------
(defmacro awhen (test &body corpo)
  `(let ((it ,test))
     (when it
       ,@corpo)))

(defvar *dati* (list 1 2 3))

(awhen (find-if #'evenp *dati*)
  (format t "trovato un pari: ~a~%" it))   ; it = 2


;; ------------------------------------------------------------
;;  4. Macro che creano definizioni: DEFUN++
;; ------------------------------------------------------------
;;  Una macro puo' generare un DEFUN. Qui creiamo un defun che
;;  stampa traccia di ogni chiamata.
;; ------------------------------------------------------------
(defmacro deftraced (name args &body body)
  `(defun ,name ,args
     (format t ">> chiamo ~a con ~a~%" ',name (list ,@args))
     (let ((r (progn ,@body)))
       (format t "<< ~a -> ~a~%" ',name r)
       r)))

(deftraced doppio (x) (* 2 x))
(doppio 21)


;; ------------------------------------------------------------
;;  5. Come debuggare una macro
;; ------------------------------------------------------------
;;     (macroexpand-1 '(forma))   -> espande UN livello
;;     (macroexpand   '(forma))   -> espande finche' possibile
;;
;;  E' il tuo migliore amico. Ogni volta che una macro "non fa
;;  quello che pensavi", espandila a mano e leggi il risultato.
;; ------------------------------------------------------------
(format t "~%espansione di awhen:~%~s~%"
        (macroexpand-1 '(awhen (get-valore)
                          (usa it))))


;; ------------------------------------------------------------
;;  6. Linee guida per scrivere macro
;; ------------------------------------------------------------
;;   1. PRIMA scrivi a mano il codice che vuoi ottenere.
;;   2. POI trova il pattern e scrivi la macro che lo produce.
;;   3. Usa GENSYM per ogni variabile TEMPORANEA che introduci
;;      dentro l'espansione.
;;   4. Valuta ogni argomento UNA SOLA volta, e nell'ordine in
;;      cui l'utente se lo aspetta.
;;   5. Non usare una macro quando una funzione basta.
;; ------------------------------------------------------------


;; ------------------------------------------------------------
;;  7. Esercizi
;; ------------------------------------------------------------

;; --- Es. 4.1: my-unless --------------------------------------
(defmacro my-unless (test &body body)
  `(if ,test nil (progn ,@body)))

(my-unless (> 1 2)
  (format t "1 NON e' maggiore di 2~%"))


;; --- Es. 4.2: with-timing ------------------------------------
;;  Misura il tempo interno di esecuzione del corpo.
(defmacro with-timing (&body body)
  (let ((t0 (gensym)))
    `(let ((,t0 (get-internal-real-time)))
       (prog1 (progn ,@body)
         (format t "tempo: ~,3fs~%"
                 (/ (- (get-internal-real-time) ,t0)
                    internal-time-units-per-second 1.0))))))

(with-timing
  (dotimes (i 1000000) (* i i))
  :fatto)


;; --- Es. 4.3: forever ----------------------------------------
;;  Crea un loop infinito (puoi uscirne con RETURN).
(defmacro forever (&body body)
  `(loop ,@body))

;;  esempio d'uso (commentato per non bloccare):
;;  (forever
;;    (format t "tick~%")
;;    (sleep 1))
