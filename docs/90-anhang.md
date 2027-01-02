# Anhang

## Beispiel einer kontrollierten NAS-Anbindung

### Zweck

Dieser Abschnitt beschreibt beispielhaft, wie ein externer Datenspeicher, etwa ein
NAS, einer KI-Umgebung kontrolliert zur Verfügung gestellt werden kann. Das NAS ist
keine Voraussetzung der Grundinstallation.

### Grundsatz

Ein NAS sollte nicht pauschal in die Agenten-VM eingebunden werden. Stattdessen wird
ein eigener Datenbereich mit einem dedizierten Benutzer und minimalen Rechten
bereitgestellt.

### Bereitstellungsvarianten

1. **Dateiübergabe:** Der Benutzer kopiert ausgewählte Dateien in einen
   Eingangsordner.
2. **Read-only-Freigabe:** Ein Dienst erhält Leserechte auf einen klar abgegrenzten
   Datenbestand.
3. **Vermittelnder Dateidienst:** Ein Dienst stellt nur geprüfte Dateioperationen
   bereit.
4. **Dedizierte Austauschfreigabe:** Ein separates Verzeichnis wird mit eng
   begrenzten Rechten eingebunden.

Die Wahl hängt vom Schutzbedarf, der gewünschten Automatisierung und den technischen
Fähigkeiten des Speichersystems ab.

### Sicherheitsregeln

- Keine pauschale Freigabe bestehender NAS-Verzeichnisse.
- Dedizierter Benutzer statt persönlichem Administrator.
- Rechte nach dem Prinzip der geringsten Rechte.
- Schreibrechte nur auf ausdrücklich vorgesehene Zielbereiche.
- Originaldaten möglichst schreibgeschützt halten.
- Sicherung und Wiederherstellung vor automatisierten Änderungen prüfen.
- Zugriffe protokollieren.

## Glossar

| Begriff | Erklärung |
|---|---|
| Agent | Anwendung, die ein Modell mit Werkzeugen und Aktionen verbindet |
| API | Programmierschnittstelle zur Kommunikation zwischen Softwarekomponenten |
| Basismodell | Modell nach dem Vortraining, noch nicht auf das Befolgen von Anweisungen trainiert |
| Chat-Vorlage | Legt fest, wie Nachrichten mit Rollen zu einem einzigen Eingabetext für das Modell zusammengesetzt werden |
| Client | Programm oder Gerät, das Anfragen an einen Server stellt |
| CLI | Command Line Interface; Bedienung eines Programms über die Kommandozeile |
| Container | Isolierte Ausführungsumgebung für Anwendungen, die typischerweise den Kernel des Host-Systems teilt |
| Embedding | Darstellung eines Textes als Zahlenvektor, mit der sich Ähnlichkeit berechnen lässt |
| Fine-Tuning | Weiteres Training eines vorhandenen Modells für eine Aufgabe oder einen Stil |
| Geringste Rechte (Least Privilege) | Prinzip, nach dem ein Benutzer oder Prozess nur die minimal notwendigen Rechte erhält |
| GGUF | Dateiformat, das Gewichte, Kennzahlen und Tokenizer eines Modells in einer Datei bündelt |
| Greedy | Auswahlverfahren, bei dem immer das wahrscheinlichste nächste Token gewählt wird |
| Hintertür (Backdoor) | In den Gewichten verankertes Fehlverhalten, das nur bei einem bestimmten Auslöser in der Eingabe auftritt |
| Host | System, auf dem die LLM-Laufzeit arbeitet |
| In-Context Learning | Fähigkeit eines Modells, Anweisungen und Beispiele im Prompt aufzugreifen, ohne dass sich seine Gewichte ändern |
| Inferenz | Anwendung eines trainierten Modells auf eine Eingabe |
| Konnektor | Anbindung eines KI-Dienstes an einen anderen Dienst des Benutzers, etwa E-Mail oder Cloud-Speicher, mit dessen Rechten |
| Kontextfenster | Anzahl der Token, die ein Modell gleichzeitig berücksichtigen kann |
| KV-Cache | Speicher für Zwischenergebnisse bereits verarbeiteter Token |
| LLM | Large Language Model; großes Sprachmodell |
| LoRA | Low-Rank Adaptation; Fine-Tuning über kleine Zusatzmatrizen statt über alle Gewichte |
| MCP | Model Context Protocol; offenes Protokoll zur Anbindung von Daten und Werkzeugen |
| MLX | Apples Framework für maschinelles Lernen auf Apple Silicon; mit mlx-lm auch Laufzeit für Sprachmodelle |
| Modelllaufzeit | Programm, das Modelle lädt, ausführt und über eine Schnittstelle bereitstellt, zum Beispiel Ollama |
| MoE | Mixture of Experts; Modellarchitektur, die je Token nur einen Teil der Gewichte nutzt |
| Multi-Agenten-System | System, in dem mehrere Agenten mit eigenem Kontext und eigenen Rechten eine Aufgabe gemeinsam bearbeiten |
| Open Source | Software mit öffentlichem Quellcode, die jeder nutzen, ändern und weitergeben darf |
| Parameter | Im Training gelernte Zahlenwerte eines Modells, auch Gewichte genannt |
| Prompt Injection | Manipulation eines Modells durch speziell formulierte Eingaben oder Inhalte |
| Quantisierung | Speicherung der Gewichte mit geringerer Genauigkeit |
| RAG | Retrieval-Augmented Generation; Antworten mit zuvor gesuchten Textstellen |
| RAM | Arbeitsspeicher; schneller Speicher, dessen Inhalt beim Ausschalten verloren geht |
| Sandbox | Technisch eingeschränkte Ausführungsumgebung |
| Sampling | Zufällige Auswahl des nächsten Tokens, gewichtet nach seiner Wahrscheinlichkeit |
| Seed | Startwert eines Zufallsgenerators; gleicher Seed ergibt dieselbe Folge von Zufallszahlen |
| Server | Programm, das auf Anfragen wartet und sie beantwortet; auch der Rechner, auf dem es läuft |
| Skill | Datei mit Anweisungen und Hilfsmitteln, die ein Agent bei Bedarf in seinen Kontext lädt |
| SSH | Verschlüsseltes Protokoll für Fernzugriff und Administration |
| Temperatur | Einstellung, die steuert, wie stark der Zufall beim Sampling wirkt; nahe 0 entspricht Greedy |
| Token | Kleinste Texteinheit, die ein Sprachmodell verarbeitet |
| Tokenizer | Zerlegt Text in Token und ordnet ihnen Nummern zu |
| Training | Schrittweise Anpassung der Parameter anhand von Daten |
| Unified Memory | Gemeinsam von CPU und GPU genutzter Speicher |
| VM | Virtuelle Maschine mit eigenem Gastbetriebssystem |
| VRAM | Eigener Speicher einer Grafikkarte |
| Werkzeugaufruf (Tool Calling) | Strukturierter Wunsch eines Modells, eine Funktion auszuführen; die Ausführung übernimmt die Anwendung |
| WSL | Windows-Subsystem für Linux; Linux-Umgebung unter Windows |

## Quellenverzeichnis

Für Betriebssysteme und Software werden vorrangig offizielle Dokumentationen verwendet.
Diese Seiten werden laufend geändert und sind vor der Umsetzung mit der installierten
Version abzugleichen. Bei Webseiten ist deshalb das Abrufdatum angegeben.

### Wissenschaftliche Veröffentlichungen

- **[Debenedetti25]** E. Debenedetti u. a.: *Defeating Prompt Injections by Design.*
  2025. <https://arxiv.org/abs/2503.18813>
- **[Dettmers23]** T. Dettmers, A. Pagnoni, A. Holtzman, L. Zettlemoyer: *QLoRA:
  Efficient Finetuning of Quantized LLMs.* 2023. <https://arxiv.org/abs/2305.14314>
- **[Egashira24]** K. Egashira, M. Vero, R. Staab u. a.: *Exploiting LLM Quantization.*
  2024. <https://arxiv.org/abs/2405.18137>
- **[Gao23]** Y. Gao u. a.: *Retrieval-Augmented Generation for Large Language Models:
  A Survey.* 2023. <https://arxiv.org/abs/2312.10997>
- **[Greshake23]** K. Greshake, S. Abdelnabi, S. Mishra, C. Endres, T. Holz, M. Fritz:
  *Not what you've signed up for: Compromising Real-World LLM-Integrated Applications
  with Indirect Prompt Injection.* 2023. <https://arxiv.org/abs/2302.12173>
- **[He25]** H. He u. a.: *Defeating Nondeterminism in LLM Inference.* Thinking
  Machines Lab, 2025.
  <https://thinkingmachines.ai/blog/defeating-nondeterminism-in-llm-inference/>
  (abgerufen am 30.12.2026)
- **[Hu21]** E. J. Hu u. a.: *LoRA: Low-Rank Adaptation of Large Language Models.*
  2021. <https://arxiv.org/abs/2106.09685>
- **[Hubinger24]** E. Hubinger, C. Denison, J. Mu u. a.: *Sleeper Agents: Training
  Deceptive LLMs that Persist Through Safety Training.* 2024.
  <https://arxiv.org/abs/2401.05566>
- **[Jiang24]** A. Q. Jiang u. a.: *Mixtral of Experts.* 2024.
  <https://arxiv.org/abs/2401.04088>
- **[Kurt26]** U. Kurt: *Which Quantization Should I Use? A Unified Evaluation of
  llama.cpp Quantization on Llama-3.1-8B-Instruct.* 2026.
  <https://arxiv.org/abs/2601.14277>
- **[Kwon23]** W. Kwon u. a.: *Efficient Memory Management for Large Language Model
  Serving with PagedAttention.* SOSP 2023. <https://arxiv.org/abs/2309.06180>
- **[Leviathan23]** Y. Leviathan, M. Kalman, Y. Matias: *Fast Inference from
  Transformers via Speculative Decoding.* ICML 2023.
  <https://arxiv.org/abs/2211.17192>
- **[Lewis20]** P. Lewis u. a.: *Retrieval-Augmented Generation for Knowledge-Intensive
  NLP Tasks.* 2020. <https://arxiv.org/abs/2005.11401>
- **[Llama3]** A. Grattafiori u. a.: *The Llama 3 Herd of Models.* 2024.
  <https://arxiv.org/abs/2407.21783>
- **[Ouyang22]** L. Ouyang u. a.: *Training language models to follow instructions with
  human feedback.* 2022. <https://arxiv.org/abs/2203.02155>
- **[Ovadia23]** O. Ovadia, M. Brief, M. Mishaeli, O. Elisha: *Fine-Tuning or Retrieval?
  Comparing Knowledge Injection in LLMs.* 2023. <https://arxiv.org/abs/2312.05934>
- **[Souly25]** A. Souly, J. Rando, E. Chapman u. a.: *Poisoning Attacks on LLMs Require
  a Near-constant Number of Poison Samples.* 2025. <https://arxiv.org/abs/2510.07192>
- **[Wang24]** L. Wang u. a.: *A survey on large language model based autonomous
  agents.* Frontiers of Computer Science 18(6), 186345, 2024.
  <https://doi.org/10.1007/s11704-024-40231-1>, Preprint:
  <https://arxiv.org/abs/2308.11432>
- **[Wang25]** H. Wang u. a.: *A Systematic Characterization of LLM Inference on GPUs.*
  2025. <https://arxiv.org/abs/2512.01644>
- **[Yuan24]** Z. Yuan u. a.: *LLM Inference Unveiled: Survey and Roofline Model
  Insights.* 2024. <https://arxiv.org/abs/2402.16363>
- **[Zhao26]** W. X. Zhao u. a.: *A Survey of Large Language Models.* Frontiers of
  Computer Science 20(12), 2012627, 2026.
  <https://doi.org/10.1007/s11704-026-60308-3>, Preprint:
  <https://arxiv.org/abs/2303.18223>

### Sicherheit

- **[MCP-Sicherheit]** Model Context Protocol: *Security Best Practices.*
  <https://modelcontextprotocol.io/docs/tutorials/security/security_best_practices>
  (abgerufen am 14.12.2026)
- **[NIST-125]** K. Scarfone, M. Souppaya, P. Hoffman: *Guide to Security for Full
  Virtualization Technologies.* NIST SP 800-125, 2011.
  <https://doi.org/10.6028/NIST.SP.800-125>
- **[NIST-190]** M. Souppaya, J. Morello, K. Scarfone: *Application Container Security
  Guide.* NIST SP 800-190, 2017. <https://doi.org/10.6028/NIST.SP.800-190>
- **[NIST-LP]** NIST: *Glossary: least privilege.*
  <https://csrc.nist.gov/glossary/term/least_privilege> (abgerufen am 14.12.2026)
- **[OWASP-LLM01]** OWASP: *LLM01:2025 Prompt Injection.*
  <https://genai.owasp.org/llmrisk/llm01-prompt-injection/> (abgerufen am 14.12.2026)
- **[OWASP-LLM03]** OWASP: *LLM03:2025 Supply Chain.*
  <https://genai.owasp.org/llmrisk/llm032025-supply-chain/> (abgerufen am 14.12.2026)
- **[OWASP-LLM04]** OWASP: *LLM04:2025 Data and Model Poisoning.*
  <https://genai.owasp.org/llmrisk/llm042025-data-and-model-poisoning/>
  (abgerufen am 14.12.2026)
- **[OWASP-LLM06]** OWASP: *LLM06:2025 Excessive Agency.*
  <https://genai.owasp.org/llmrisk/llm062025-excessive-agency/>
  (abgerufen am 14.12.2026)
- **[OWASP-LLM07]** OWASP: *LLM07:2025 System Prompt Leakage.*
  <https://genai.owasp.org/llmrisk/llm072025-system-prompt-leakage/>
  (abgerufen am 14.12.2026)
- **[OWASP-LLM08]** OWASP: *LLM08:2025 Vector and Embedding Weaknesses.*
  <https://genai.owasp.org/llmrisk/llm082025-vector-and-embedding-weaknesses/>
  (abgerufen am 14.12.2026)
- **[Willison23]** S. Willison: *The Dual LLM pattern for building AI assistants that
  can resist prompt injection.* 2023.
  <https://simonwillison.net/2023/Apr/25/dual-llm-pattern/>
  (abgerufen am 30.12.2026)

### Apple

- **[Apple-ACL]** Apple: *File System Programming Guide: File System Basics* (Archiv).
  <https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html>
  (abgerufen am 14.12.2026)
- **[Apple-Dateien]** Apple: *Controlling app access to files in macOS.* Apple Platform
  Security. <https://support.apple.com/guide/security/secddd1d86a6/web>
  (abgerufen am 14.12.2026)
- **[Apple-Energie]** Apple: *Mac mini power consumption and thermal output (BTU)
  information.* <https://support.apple.com/en-us/103253> (abgerufen am 14.12.2026)
- **[Apple-FileVault]** Apple: *Managing FileVault in macOS.* Apple Platform Security.
  <https://support.apple.com/guide/security/sec8447f5049/web> (abgerufen am 14.12.2026)
- **[Apple-Firewall]** Apple: *Block connections to your Mac with a firewall.*
  <https://support.apple.com/guide/mac-help/mh34041/mac> (abgerufen am 14.12.2026)
- **[Apple-Metal]** Apple: *recommendedMaxWorkingSetSize.* Metal-Dokumentation.
  <https://developer.apple.com/documentation/metal/mtldevice/recommendedmaxworkingsetsize>
  (abgerufen am 14.12.2026)
- **[Apple-Mini]** Apple: *Mac mini (M6 or M5 Pro) – Tech Specs.*
  <https://support.apple.com/en-us/128108> (abgerufen am 14.12.2026)
- **[Apple-Sandbox]** Apple: *Protecting user data with App Sandbox.*
  <https://developer.apple.com/documentation/security/protecting-user-data-with-app-sandbox>
  (abgerufen am 14.12.2026)
- **[Apple-SSH]** Apple: *Allow a remote computer to access your Mac.*
  <https://support.apple.com/guide/mac-help/mchlp1066/mac> (abgerufen am 14.12.2026)
- **[Apple-SSH-FV]** Apple: *apple_ssh_and_filevault(7).* Handbuchseite in macOS,
  aufrufbar mit `man apple_ssh_and_filevault`; hier gelesen als Kopie unter
  <https://keith.github.io/xcode-man-pages/apple_ssh_and_filevault.7.html>
  (abgerufen am 14.12.2026)
- **[Apple-SSV]** Apple: *Signed system volume security.* Apple Platform Security.
  <https://support.apple.com/guide/security/secd698747c9/web> (abgerufen am 14.12.2026)

### Software und Hardware

- **[A2A]** A2A Project: *Agent2Agent (A2A) Protocol Specification.*
  <https://a2a-protocol.org/latest/specification/>
  (abgerufen am 30.12.2026)
- **[ChatGPT-Apps]** OpenAI: *Connected apps in ChatGPT.*
  <https://help.openai.com/en/articles/11487775-connected-apps-in-chatgpt>
  (abgerufen am 21.12.2026)
- **[Claude-Chrome]** Anthropic: *Use Claude Code with Chrome.*
  <https://code.claude.com/docs/en/chrome>
  (abgerufen am 14.12.2026)
- **[Claude-Code-Daten]** Anthropic: *Claude Code: Data usage.*
  <https://code.claude.com/docs/en/data-usage>
  (abgerufen am 14.12.2026)
- **[Claude-Code-MCP]** Anthropic: *Claude Code: Connect Claude Code to tools via MCP.*
  <https://code.claude.com/docs/en/mcp>
  (abgerufen am 27.12.2026)
- **[Claude-Code-Skills]** Anthropic: *Claude Code: Extend Claude with skills.*
  <https://code.claude.com/docs/en/skills>
  (abgerufen am 30.12.2026)
- **[Claude-Code-Subagents]** Anthropic: *Claude Code: Create custom subagents.*
  <https://code.claude.com/docs/en/sub-agents>
  (abgerufen am 30.12.2026)
- **[Claude-Code-Sandbox]** Anthropic: *Claude Code: Bash sandboxing overview.*
  <https://code.claude.com/docs/en/sandboxing>
  (abgerufen am 14.12.2026)
- **[Claude-Code-Sicherheit]** Anthropic: *Claude Code: Security.*
  <https://code.claude.com/docs/en/security>
  (abgerufen am 14.12.2026)
- **[Claude-Konnektoren]** Anthropic: *Use connectors to extend Claude's capabilities.*
  <https://support.claude.com/en/articles/11176164-use-connectors-to-extend-claude-s-capabilities>
  (abgerufen am 14.12.2026)
- **[Codex-Sandbox]** OpenAI: *Sandbox.*
  <https://learn.chatgpt.com/docs/sandboxing>
  (abgerufen am 14.12.2026)
- **[Docker-Sicherheit]** Docker: *Docker Engine security.*
  <https://docs.docker.com/engine/security/>
  (abgerufen am 14.12.2026)
- **[Docker-VMM]** Docker: *Virtual Machine Manager.*
  <https://docs.docker.com/desktop/features/vmm/> (abgerufen am 14.12.2026)
- **[GGUF]** ggml: *GGUF.* Beschreibung des Dateiformats.
  <https://github.com/ggml-org/ggml/blob/master/docs/gguf.md> (abgerufen am 14.12.2026)
- **[Homebrew]** Homebrew: *Installation.* <https://docs.brew.sh/Installation>
  (abgerufen am 14.12.2026)
- **[Llama2-C]** A. Karpathy: *llama2.c.*
  <https://github.com/karpathy/llama2.c> (abgerufen am 14.12.2026)
- **[Llama-Bench]** llama.cpp: *llama-bench.*
  <https://github.com/ggml-org/llama.cpp/blob/master/tools/llama-bench/README.md>
  (abgerufen am 14.12.2026)
- **[Llama-Lizenz]** llama.cpp: *LICENSE.*
  <https://github.com/ggml-org/llama.cpp/blob/master/LICENSE> (abgerufen am 14.12.2026)
- **[Llama-Quantize]** llama.cpp: *quantize.*
  <https://github.com/ggml-org/llama.cpp/blob/master/tools/quantize/README.md>
  (abgerufen am 14.12.2026)
- **[LMStudio]** LM Studio: *Welcome to LM Studio Docs.*
  <https://lmstudio.ai/docs/app> (abgerufen am 30.12.2026)
- **[LMStudio-AGB]** LM Studio: *App Terms of Service.*
  <https://lmstudio.ai/app-terms> (abgerufen am 30.12.2026)
- **[LMStudio-MLX]** LM Studio: *mlx-engine.*
  <https://github.com/lmstudio-ai/mlx-engine> (abgerufen am 30.12.2026)
- **[LMStudio-Offline]** LM Studio: *Offline Operation.*
  <https://lmstudio.ai/docs/app/offline> (abgerufen am 30.12.2026)
- **[MCP-Architektur]** Model Context Protocol: *Architecture overview.*
  <https://modelcontextprotocol.io/docs/learn/architecture> (abgerufen am 14.12.2026)
- **[MCP-Spec]** Model Context Protocol: *Specification.*
  <https://modelcontextprotocol.io/specification/latest> (abgerufen am 14.12.2026)
- **[MLX]** Apple: *MLX: Unified Memory.*
  <https://ml-explore.github.io/mlx/build/html/usage/unified_memory.html>
  (abgerufen am 14.12.2026)
- **[MLX-LM]** Apple: *MLX LM.*
  <https://github.com/ml-explore/mlx-lm> (abgerufen am 30.12.2026)
- **[MLX-LoRA]** Apple: *MLX LM: Fine-Tuning with LoRA or QLoRA.*
  <https://github.com/ml-explore/mlx-lm/blob/main/mlx_lm/LORA.md>
  (abgerufen am 14.12.2026)
- **[MLX-Repo]** Apple: *MLX.* <https://github.com/ml-explore/mlx>
  (abgerufen am 30.12.2026)
- **[NVIDIA-GPU]** NVIDIA: *Compare GeForce Graphics Cards.*
  <https://www.nvidia.com/en-us/geforce/graphics-cards/compare/>
  (abgerufen am 14.12.2026)
- **[NVIDIA-Metriken]** NVIDIA: *NIM LLM Benchmarking: Metrics.*
  <https://docs.nvidia.com/nim/benchmarking/llm/latest/metrics.html>
  (abgerufen am 14.12.2026)
- **[Ollama-API]** Ollama: *API: Introduction.*
  <https://docs.ollama.com/api/introduction> (abgerufen am 14.12.2026)
- **[Ollama-Auth]** Ollama: *Authentication.*
  <https://docs.ollama.com/api/authentication> (abgerufen am 14.12.2026)
- **[Ollama-Embeddings]** Ollama: *Embeddings.*
  <https://docs.ollama.com/capabilities/embeddings> (abgerufen am 14.12.2026)
- **[Ollama-FAQ]** Ollama: *Local FAQ.* <https://docs.ollama.com/faq>
  (abgerufen am 14.12.2026)
- **[Ollama-GGUF]** Ollama: *Improved performance and model support with GGUF.* 2026.
  <https://ollama.com/blog/improved-performance-and-model-support-with-gguf>
  (abgerufen am 30.12.2026)
- **[Ollama-GPU]** Ollama: *Hardware support.* <https://docs.ollama.com/gpu>
  (abgerufen am 14.12.2026)
- **[Ollama-Kontext]** Ollama: *Context length.* <https://docs.ollama.com/context-length>
  (abgerufen am 30.12.2026)
- **[Ollama-Lizenz]** Ollama: *LICENSE.*
  <https://github.com/ollama/ollama/blob/main/LICENSE> (abgerufen am 14.12.2026)
- **[Ollama-MLX]** Ollama: *Ollama is now powered by MLX on Apple Silicon in preview.* 2026.
  <https://ollama.com/blog/mlx> (abgerufen am 30.12.2026)
- **[Ollama-MLX-Leistung]** Ollama: *Ollama's highest performance on Apple Silicon yet
  with MLX.* 2026. <https://ollama.com/blog/mlx-performance> (abgerufen am 30.12.2026)
- **[Ollama-Modelfile]** Ollama: *Modelfile Reference.*
  <https://docs.ollama.com/modelfile>
  (abgerufen am 30.12.2026)
- **[Ollama-Tools]** Ollama: *Tool calling.*
  <https://docs.ollama.com/capabilities/tool-calling> (abgerufen am 14.12.2026)
- **[Ollama-Vision]** Ollama: *Vision.*
  <https://docs.ollama.com/capabilities/vision> (abgerufen am 21.12.2026)
- **[OpenWebUI]** Open WebUI: *Hardening Open WebUI.*
  <https://docs.openwebui.com/getting-started/advanced-topics/hardening/>
  (abgerufen am 14.12.2026)
- **[OpenWebUI-MCP]** Open WebUI: *MCP Servers.*
  <https://docs.openwebui.com/features/tools/mcp> (abgerufen am 14.12.2026)
- **[OpenWebUI-Wissen]** Open WebUI: *Knowledge & Documents.*
  <https://docs.openwebui.com/features/knowledge/> (abgerufen am 14.12.2026)
- **[UTM-Netzwerk]** UTM: *Network.*
  <https://docs.getutm.app/settings-qemu/devices/network/network/>
  (abgerufen am 14.12.2026)
- **[WSL-Dateirechte]** Microsoft: *File Permissions for WSL.*
  <https://learn.microsoft.com/en-us/windows/wsl/file-permissions>
  (abgerufen am 14.12.2026)
- **[WSL-Dateisysteme]** Microsoft: *Working across file systems.*
  <https://learn.microsoft.com/en-us/windows/wsl/filesystems>
  (abgerufen am 14.12.2026)
- **[WSL-Konfiguration]** Microsoft: *Advanced settings configuration in WSL.*
  <https://learn.microsoft.com/en-us/windows/wsl/wsl-config>
  (abgerufen am 14.12.2026)
