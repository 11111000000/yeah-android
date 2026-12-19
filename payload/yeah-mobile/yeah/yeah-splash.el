;;; yeah-splash.el --- the dashboard of Yeah Mobile -*- lexical-binding: t; -*-
;;
;; Copyright (C) 2026  Petr Kosov
;;
;; This file is part of Yeah.
;;
;; Yeah is free software: you can redistribute it and/or modify
;; it under the terms of the Apache License, Version 2.0.

;;; Commentary:
;;
;; The first screen of the app is a dashboard, not a passing picture:
;; the logo, the version and large touch buttons for everything a
;; person does before the agent talks -- open the agent, fill the key,
;; inspect the diagnostics.  Nothing happens on a timer: the person
;; taps, the app moves (the auto-jump to the settings annoyed the live
;; run of 2026-12-19).  Pure Elisp on top of the Android port; the
;; launcher icon already covers the system-level splash.

;;; Code:

(defvar yeah-splash--done nil)

(defvar yeah-splash--button-face
  '(:height 1.5 :weight bold)
  "The face of a splash button: large for the fingertip.")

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
  (unless yeah-splash--done
    (setq yeah-splash--done t)
    (let ((buffer (get-buffer "*splash*")))
      (when buffer
	(kill-buffer buffer)))
    (yeah-mobile--setup)))

(defun yeah-splash--settings ()
  "Open the settings file, copying the template when it is absent."
  (interactive)
  (unless (file-exists-p
           (expand-file-name "settings.el" yeah-mobile-home))
    (copy-file
     (expand-file-name "lib/settings-template.el" yeah-mobile-home)
     (expand-file-name "settings.el" yeah-mobile-home) t))
  (find-file (expand-file-name "settings.el" yeah-mobile-home))
  (goto-char (point-max)))

(defun yeah-splash--doctor ()
  "Open the diagnostics of the local Yeah runtime."
  (interactive)
  (if (fboundp 'yeah-doctor-ui-open)
      (yeah-doctor-ui-open)
    (message "Doctor недоступен в этой сборке")))

(defun yeah-splash-show ()
  "Display the Yeah Mobile dashboard in the selected window."
  (switch-to-buffer (get-buffer-create "*splash*"))
  (let ((inhibit-read-only t))
    (erase-buffer)
    (insert "\n")
    (condition-case nil
	(progn
	  (insert-image (create-image
			 (expand-file-name "lib/yeah/logo.png" yeah-mobile-home)
			 'png nil :width 280))
	  (insert "\n\n"))
      (error (insert "\n")))
    (insert (propertize "Yeah Mobile"
			'face '(:height 2.4 :weight bold
				:family "Fira Sans"))
	    "\n\n")
    (insert "Сборка Emacs для Android:\n")
    (insert "агент Yeah и TLS — в одном приложении.\n\n")
    (insert (format "Сборка %s · Emacs %s\n\n"
		    (if (boundp 'yeah-mobile-version)
			yeah-mobile-version
		      "dev")
		    emacs-version))
    (insert-button "  Открыть агента  "
		   'face yeah-splash--button-face
		   'action (lambda (_) (yeah-splash--continue)))
    (insert "\n\n")
    (insert-button "  Настройки ключа  "
		   'face yeah-splash--button-face
		   'action (lambda (_) (yeah-splash--settings)))
    (insert "\n\n")
    (insert-button "  Диагностика  "
		   'face yeah-splash--button-face
		   'action (lambda (_) (yeah-splash--doctor)))
    (insert "\n\n")
    (insert (propertize "Ключ хранится в settings.el и никуда не отправляется."
			'face '(:height 0.9))))
  (setq buffer-read-only t))

(defun yeah-splash-run ()
  "Show the Yeah Mobile dashboard."
  (yeah-splash--ensure-directories)
  (if (display-graphic-p)
      (yeah-splash-show)
    (yeah-mobile--setup)))

(provide 'yeah-splash)
;;; yeah-splash.el ends here
