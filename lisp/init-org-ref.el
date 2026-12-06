;;; init-org-ref.el --- Initialize org-ref -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package helm-bibtex
  :defer t
  :after (helm)
  :init
  (setq bibtex-completion-bibliography '("~/org/bibliography/references.bib")
        bibtex-completion-library-path '("~/org/bibliography/bibtex-pdfs")
        bibtex-completion-notes-path "~/org/bibliography/helm-bibtex-notes"
        bibtex-completion-notes-template-multiple-files "* ${author-or-editor}, ${title}, ${journal}, (${year}) :${=type=}: \n\nSee [[cite:&${=key=}]]\n"

        bibtex-completion-additional-search-fields '(keywords)
        bibtex-completion-display-formats
        '((article       . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${journal:40}")
          (inbook        . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} Chapter ${chapter:32}")
          (incollection  . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${booktitle:40}")
          (inproceedings . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*} ${booktitle:40}")
          (t             . "${=has-pdf=:1}${=has-note=:1} ${year:4} ${author:36} ${title:*}"))
        bibtex-completion-pdf-open-function #'find-file))

;; Install and configure `org-ref'.
;; As specified in org-ref manual: https://github.com/jkitchin/org-ref/blob/master/org-ref.org
(use-package org-ref
  :defer t
  :preface
  (defun rp/org-ref-load-and-configure ()
    "Load and configure `org-ref' and its Helm integration in the current Org buffer."
    (require 'bibtex)
    (require 'helm-bibtex)
    (require 'org-ref)
    (require 'org-ref-helm)

    (require 'org-ref-arxiv nil t)
    (require 'org-ref-scopus nil t)
    (require 'org-ref-wos nil t)

    (setq bibtex-autokey-year-length 4
	  bibtex-autokey-name-year-separator "-"
	  bibtex-autokey-year-title-separator "-"
	  bibtex-autokey-titleword-separator "-"
	  bibtex-autokey-titlewords 2
	  bibtex-autokey-titlewords-stretch 1
	  bibtex-autokey-titleword-length 5)
    (setq-local org-ref-insert-link-function #'org-ref-insert-link-hydra/body
		org-ref-insert-cite-function #'org-ref-cite-insert-helm
		org-ref-insert-label-function #'org-ref-insert-label-link
		org-ref-insert-ref-function #'org-ref-insert-ref-link
		org-ref-cite-onclick-function (lambda (_) (org-ref-citation-hydra/body))))
  :after org
  :hook (org-mode . rp/org-ref-load-and-configure)
  :bind
  (:map org-mode-map
	("C-c ]" . org-ref-insert-link)
	("s-[" . org-ref-insert-link-hydra/body))
  (:map bibtex-mode-map
	("H-b" . org-ref-bibtex-hydra/body))
  :config
  ;; It seems that `org-ref-export-to-pdf' does a better job of exporting
  ;; to PDF than the built-in `org-latex-export-to-pdf'; however, it's best
  ;; to keep them both.
  (defun rp/org-ref-export-to-pdf ()
    "Export the current `org-mode' buffer to PDF using `org-ref'."
    (when (derived-mode-p 'org-mode)
      (message "Automatic export will use org-ref-export-to-pdf.")
      (org-ref-export-to-pdf)))

  (defun rp/toggle-org-ref-export-to-pdf ()
    "Toggle automatic export to PDF of the current `org-mode' buffer using `org-ref'."
    (interactive)
    (if (memq #'rp/org-ref-export-to-pdf after-save-hook)
	(progn
          (remove-hook 'after-save-hook #'rp/org-ref-export-to-pdf t)
          (message "Disabled automatic export to pdf (via org-ref) for current buffer."))
      (add-hook 'after-save-hook #'rp/org-ref-export-to-pdf nil t)
      (message "Enabled automatic export to pdf (via org-ref) for current buffer."))))

(provide 'init-org-ref)

;; Local Variables:
;; coding: utf-8
;; End:
;;; init-org-ref.el ends here
