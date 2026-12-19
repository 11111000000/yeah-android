;;; yeah-splash.el --- splash screen of Yeah Mobile -*- lexical-binding: t; -*-
;;
;; Copyright (C) 2026  Petr Kosov
;;
;; This file is part of Yeah.
;;
;; Yeah is free software: you can redistribute it and/or modify
;; it under the terms of the Apache License, Version 2.0.

;;; Commentary:
;;
;; The first screen of the app: the project logo, a short description
;; and the build version, then the agent setup takes over.  Pure Elisp
;; on top of the Android port -- the launcher icon already covers the
;; system-level splash, this screen carries the words.  The screen is
;; shown once per start; a timer hands over to the setup automatically,
;; or the buttons do it earlier.

;;; Code:

(defvar yeah-splash--timer nil)
(defvar yeah-splash--done nil)

(defun yeah-splash--ensure-directories ()
  "Create Yeah's data directories so the doctor reports them ready.
The session and input directories arise on demand; the artifacts one
does not, and the doctor of the live run of 2026-12-19 named it as
missing."
  (dolist (dir (list (bound-and-true-p yeah-data-home)
                     (bound-and-true-p yeah-input-directory)
                     (bound-and-true-p yeah-result-artifact-directory)))
    (when (stringp dir)
      (make-directory dir t))))

(defun yeah-splash--continue ()
  "Leave the splash screen and run the agent setup."
  (interactive)
  (when yeah-splash--timer
    (cancel-timer yeah-splash--timer)
    (setq yeah-splash--timer nil))
  (unless yeah-splash--done
    (setq yeah-splash--done t)
    (let ((buffer (get-buffer "*splash*")))
      (when buffer
	(kill-buffer buffer)))
    (yeah-mobile--setup)))

(defun yeah-splash-show ()
  "Display the Yeah Mobile splash screen in the selected window."
  (switch-to-buffer (get-buffer-create "*splash*"))
  (let ((inhibit-read-only t))
    (erase-buffer)
    (insert "\n\n")
    (condition-case nil
	(progn
	  (insert-image (create-image
			 (expand-file-name "lib/yeah/logo.png" yeah-mobile-home)
			 'png nil :width 220))
	  (insert "\n\n"))
      (error (insert "\n\n")))
    (insert (propertize "Yeah Mobile"
			'face '(:height 2.2 :weight bold
				:family "variable-pitch"))
	    "\n\n")
    (insert "Приватная сборка Emacs для Android:\n")
    (insert "агент Yeah, busybox и TLS — в одном приложении.\n\n")
    (insert (format "Сборка %s · Emacs %s\n\n"
		    (if (boundp 'yeah-mobile-version)
			yeah-mobile-version
		      "dev")
		    emacs-version))
    (insert-button "[Открыть агента]"
		   'action (lambda (_) (yeah-splash--continue)))
    (insert "  ")
    (insert-button "[Настройки ключа]"
		   'action (lambda (_)
			     (find-file
			      (expand-file-name
			       "settings.el" yeah-mobile-home)))))
  (setq buffer-read-only t)
  (setq yeah-splash--timer
	(run-at-time 3.5 nil #'yeah-splash--continue)))

(defun yeah-splash-run ()
  "Show the splash screen, then hand over to the agent setup."
  (yeah-splash--ensure-directories)
  (if (display-graphic-p)
      (progn
	(yeah-splash-show)
	(add-hook 'kill-emacs-hook
		  (lambda ()
		    (when yeah-splash--timer
		      (cancel-timer yeah-splash--timer)))))
    (yeah-mobile--setup)))

(provide 'yeah-splash)
;;; yeah-splash.el ends here
