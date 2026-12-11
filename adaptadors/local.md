# Muntar el kit en un model local (Ollama, llama.cpp, LM Studio)

Aquí és on la "domesticació" pot pesar més que la del proveïdor.

1. **System prompt**: concatenar `soul.md` + `instruccions-projecte.md` al
   `SYSTEM` d'un Modelfile d'Ollama. Control total, sense capes del proveïdor al damunt.
2. **Context**: RAG sobre `context/` i els teus textos (p. ex. Open WebUI o AnythingLLM).
3. **Fine-tuning / LoRA**: convertir l'historial de correccions (`git log` d'aquest kit
   + converses on corregies) en parells pregunta/resposta preferida i entrenar una LoRA
   sobre un model de pesos oberts (Llama, Mistral, Qwen). Eines: Unsloth, Axolotl.
   Això sí que canvia el comportament de base.
