;; ============================================================
;;  MEDIO 2 - Lambda e Closures
;; ============================================================
;;
;;  LAMBDA  = funzione "anonima" (senza nome).
;;  CLOSURE = una funzione che "si ricorda" le variabili
;;            dell'ambiente in cui e' stata creata.
;;
;;  Sono il concetto che rende Lisp davvero potente.
;; ============================================================


;; ------------------------------------------------------------
;;  1. LAMBDA: funzioni usa-e-getta
;; ------------------------------------------------------------
;;     (lambda (PARAMETRI) CORPO)
;;
;;  Valore: un oggetto-funzione. Per chiamarlo usa funcall/apply,
;;  oppure scrivilo in posizione di funzione: ((lambda ...) arg).
;; ------------------------------------------------------------
(format t "~a~%" ((lambda (x y) (+ x y)) 3 4))        ; 7
(format t "~a~%" (funcall (lambda (s) (length s)) "ciao"))   ; 4

;;  Usatissima con mapcar/remove-if/reduce quando non vuoi
;;  creare una funzione nominale solo per una volta:
(format t "~a~%" (mapcar (lambda (x) (* x x x)) '(1 2 3 4)))  ; (1 8 27 64)


;; ------------------------------------------------------------
;;  2. CHIUSURA: catturare variabili esterne
;; ------------------------------------------------------------
;;  Una lambda "chiude sopra" le variabili visibili nel punto
;;  in cui e' stata creata. Anche DOPO che quel punto e' finito,
;;  la lambda continua ad accedervi.
;; ------------------------------------------------------------
(defun fai-contatore ()
  "Restituisce una funzione che ogni chiamata ritorna +1."
  (let ((n 0))
    (lambda ()
      (incf n)               ; 'n' vive finche' la closure vive
      n)))

(defvar *c1* (fai-contatore))
(defvar *c2* (fai-contatore))    ; contatore INDIPENDENTE da *c1*

(format t "c1 -> ~a~%" (funcall *c1*))   ; 1
(format t "c1 -> ~a~%" (funcall *c1*))   ; 2
(format t "c1 -> ~a~%" (funcall *c1*))   ; 3
(format t "c2 -> ~a~%" (funcall *c2*))   ; 1  (ha la SUA n)


;; ------------------------------------------------------------
;;  3. Closure con stato: mini-contatore con reset
;; ------------------------------------------------------------
;;  Restituiamo una LISTA di funzioni che condividono lo stato.
(defun fai-contatore/resettabile ()
  (let ((n 0))
    (list
     (lambda () (incf n) n)        ; increment
     (lambda () n)                 ; get
     (lambda () (setf n 0)))))     ; reset

(let* ((c (fai-contatore/resettabile))
       (inc (first c))
       (get (second c))
       (rst (third c)))
  (funcall inc)
  (funcall inc)
  (funcall inc)
  (format t "ora = ~a~%" (funcall get))   ; 3
  (funcall rst)
  (format t "dopo reset = ~a~%" (funcall get))) ; 0


;; ------------------------------------------------------------
;;  4. Currying (in stile Lisp)
;; ------------------------------------------------------------
;;  Currying = trasformare f(a,b) in f(a)(b).
;;  Utile quando vuoi "pre-riempire" un argomento.
;; ------------------------------------------------------------
(defun curry (f &rest args-fissi)
  "Restituisce una funzione che chiama F con ARGS-FISSI davanti."
  (lambda (&rest args-rimasti)
    (apply f (append args-fissi args-rimasti))))

(defvar *aggiungi10* (curry #'+ 10))
(format t "~a~%" (funcall *aggiungi10* 5))    ; 15
(format t "~a~%" (mapcar (curry #'* 3) '(1 2 3 4)))   ; (3 6 9 12)


;; ------------------------------------------------------------
;;  5. Perche' le closure sono potenti
;; ------------------------------------------------------------
;;  Con una closure implementi:
;;     - contatori e accumulatori privati
;;     - oggetti "a mano" (prima di CLOS)
;;     - memoizzazione (cache del risultato)
;;     - callback con contesto
;;     - generatori / iteratori
;;
;;  Esempio: memoizzazione banale di una funzione unaria.
;; ------------------------------------------------------------
(defun memoizza (f)
  (let ((cache (make-hash-table :test #'equal)))
    (lambda (x)
      (multiple-value-bind (valore presente) (gethash x cache)
        (if presente
            valore
            (setf (gethash x cache) (funcall f x)))))))

(defvar *fib-lento*
  (labels ((f (n) (if (< n 2) n (+ (f (- n 1)) (f (- n 2))))))
    #'f))

(defvar *fib-veloce* (memoizza *fib-lento*))
;;  Nota: questa memo cache-a SOLO la chiamata piu' esterna;
;;  per davvero memoizzare fibonacci devi definire la ricorsione
;;  in termini della versione memoizzata.
(format t "fib(30) = ~a~%" (funcall *fib-veloce* 30))


;; ------------------------------------------------------------
;;  6. Esercizi
;; ------------------------------------------------------------

;; --- Es. 2.1: fai-sommatore ----------------------------------
;;  Crea una closure che accumula somme.
(defun fai-sommatore ()
  (let ((tot 0))
    (lambda (x) (incf tot x) tot)))

(defvar *s* (fai-sommatore))
(format t "~a ~a ~a~%" (funcall *s* 10) (funcall *s* 5) (funcall *s* 100))
;;  10 15 115


;; --- Es. 2.2: flip -------------------------------------------
;;  (flip f) ritorna una funzione che scambia i due argomenti.
(defun flip (f)
  (lambda (a b) (funcall f b a)))

(format t "~a~%" (funcall (flip #'-) 3 10))   ; 10-3 = 7


;; --- Es. 2.3: once-fn ----------------------------------------
;;  Restituisce una funzione che chiama F solo la PRIMA volta;
;;  dalle successive ritorna nil.
(defun once-fn (f)
  (let ((fatto nil))
    (lambda (&rest args)
      (unless fatto
        (setf fatto t)
        (apply f args)))))

(defvar *saluta-una-volta*
  (once-fn (lambda () (format t "Ciao!~%"))))

(funcall *saluta-una-volta*)   ; stampa Ciao!
(funcall *saluta-una-volta*)   ; non stampa nulla
