document.addEventListener("DOMContentLoaded", function () {
  initAutosave()
})

function initAutosave() {
  var forms = document.querySelectorAll("form[data-autosave]")
  if (!forms.length) return

  var DELAY = 2000
  var OK_DELAY = 2500
  var SPINNER = '<span class="spinner-border spinner-border-sm" role="status" aria-label="Enregistrement"></span>'
  var CHECK = "\u2713"
  var WARNING = "\u26A0\uFE0E"

  forms.forEach(function (form) {
    var input = document.querySelector(form.dataset.autosave)
    var indicator = form.querySelector("[data-autosave-indicator]")
    if (!input) return

    var lastSaved = input.value
    var timer = null
    var okTimer = null
    var saving = false

    function setState(state) {
      if (!indicator) return
      clearTimeout(okTimer)
      indicator.classList.remove("autosave-indicator--ok", "autosave-indicator--error")
      indicator.innerHTML = ""
      if (state === "saving") {
        indicator.innerHTML = SPINNER
      } else if (state === "ok") {
        indicator.classList.add("autosave-indicator--ok")
        indicator.innerHTML = CHECK
        okTimer = setTimeout(function () {
          indicator.classList.remove("autosave-indicator--ok")
          indicator.innerHTML = ""
        }, OK_DELAY)
      } else if (state === "error") {
        indicator.classList.add("autosave-indicator--error")
        indicator.innerHTML = WARNING
      }
    }

    function save() {
      var value = input.value
      if (saving || value === lastSaved || value.trim() === "") return

      saving = true
      setState("saving")

      var token = document.querySelector("meta[name='csrf-token']")
      fetch(form.action, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": token ? token.content : ""
        },
        body: JSON.stringify({ "note[text]": value })
      }).then(function (response) {
        if (!response.ok) throw new Error("HTTP " + response.status)
        lastSaved = value
        setState("ok")
      }).catch(function () {
        setState("error")
      }).finally(function () {
        saving = false
      })
    }

    input.addEventListener("input", function () {
      clearTimeout(timer)
      timer = setTimeout(save, DELAY)
    })
  })
}
