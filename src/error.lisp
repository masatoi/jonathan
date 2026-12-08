(in-package :cl-user)
(defpackage jonathan.error
  (:use :cl)
  (:export :<jonathan-error>
           :<jonathan-unexpected-eof-error>
           :<jonathan-incomplete-json-error>
           :<jonathan-not-supported-error>
           :<jonathan-without-tail-surrogate-error>
           :<jonathan-number-out-of-range-error>))
(in-package :jonathan.error)

(define-condition <jonathan-error> (simple-error)
  ()
  (:documentation "Base condition of jonathan-errors."))

(define-condition <jonathan-unexpected-eof-error> (<jonathan-error>)
  ((object :initarg :object :documentation "Parsing object slot."))
  (:report
   (lambda (condition stream)
     (with-slots (object) condition
       (format stream "Unexpected EOF found:~%~a~%" object))))
  (:documentation "Unexpecded EOF error."))

(define-condition <jonathan-incomplete-json-error> (<jonathan-error>)
  ((object :initarg :object :documentation "Parsing objcet slot."))
  (:report
   (lambda (condition stream)
     (with-slots (object) condition
       (format stream "Incomplete JSON string:~%~a~%" object))))
  (:documentation "Incomplete JSON string error."))

(define-condition <jonathan-not-supported-error> (<jonathan-error>)
  ((object :initarg :object :documentation "Not supported object slot."))
  (:report
   (lambda (condition stream)
     (with-slots (object) condition
       (format stream "~a is not supported." object)))))

(define-condition <jonathan-without-tail-surrogate-error> (<jonathan-error>)
  ()
  (:report
   (lambda (condition stream)
     (declare (ignore condition))
     (format stream "Lead Surrogate without Tail Surrogate"))))

;; Carries only the offending size, not the input: the input can be megabytes long,
;; and this report ends up in request logs.
(define-condition <jonathan-number-out-of-range-error> (<jonathan-error>)
  ((what :initarg :what :documentation "Which limit was exceeded.")
   (size :initarg :size :documentation "The size that exceeded it.")
   (limit :initarg :limit :documentation "The limit."))
  (:report
   (lambda (condition stream)
     (with-slots (what size limit) condition
       (format stream "Number ~a ~a exceeds the limit of ~a." what size limit))))
  (:documentation "A number too long, or with too large an exponent, to parse safely."))
