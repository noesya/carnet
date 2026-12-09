document.addEventListener("DOMContentLoaded", function () {
  initDictation()
})

function initDictation() {
  var buttons = document.querySelectorAll("[data-dictate]")
  if (!buttons.length) return

  var Recognition = window.SpeechRecognition || window.webkitSpeechRecognition
  var defaultStatus = "La dictée utilise le microphone de votre appareil."
  var status = document.querySelector("[data-dictate-status]")

  function setStatus(message) {
    if (status) status.textContent = message
  }

  buttons.forEach(function (button) {
    var target = document.querySelector(button.dataset.dictate)
    if (!target) return

    var label = button.querySelector("[data-dictate-label]")

    if (!Recognition) {
      button.disabled = true
      button.title = "La dictée n'est pas disponible dans ce navigateur."
      setStatus("La dictée n'est pas disponible dans ce navigateur.")
      return
    }

    var recognition = new Recognition()
    recognition.lang = "fr-FR"
    recognition.continuous = true
    recognition.interimResults = false
    var listening = false

    function setListening(value) {
      listening = value
      button.setAttribute("aria-pressed", value ? "true" : "false")
      button.classList.toggle("btn-danger", value)
      button.classList.toggle("btn-outline-secondary", !value)
      if (label) label.textContent = value ? "Arrêter" : "Dicter"
    }

    button.addEventListener("click", function () {
      if (listening) {
        recognition.stop()
      } else {
        try {
          recognition.start()
        } catch (error) {
          setListening(false)
        }
      }
    })

    recognition.addEventListener("start", function () {
      setListening(true)
      setStatus("Dictée en cours… Cliquez sur Arrêter pour terminer.")
    })
    recognition.addEventListener("end", function () {
      setListening(false)
      setStatus(defaultStatus)
    })
    recognition.addEventListener("error", function () {
      setListening(false)
      setStatus("La dictée s'est arrêtée. Vérifiez l'accès au microphone.")
    })

    recognition.addEventListener("result", function (event) {
      var transcript = ""
      for (var i = event.resultIndex; i < event.results.length; i++) {
        if (event.results[i].isFinal) transcript += event.results[i][0].transcript
      }
      if (!transcript) return

      var separator = target.value.trim() === "" ? "" : " "
      target.value = target.value.replace(/\s+$/, "") + separator + transcript.trim()
      target.dispatchEvent(new Event("input", { bubbles: true }))
      target.focus()
    })
  })
}
