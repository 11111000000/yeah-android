;; Yeah Mobile — настройки нейросети (впишите ключ и сохраните: C-x C-s).
(setq gptel-api-key "ВСТАВЬТЕ-КЛЮЧ-GLM")
(setq gptel-backend
      (gptel-make-openai "GLM" :host "api.z.ai"
        :endpoint "/api/paas/v4/chat/completions"
        :models '(glm-5.3-flash glm-4.6)))
(setq gptel-model 'glm-5.3-flash)
