document.addEventListener("DOMContentLoaded", function () {
  initBackup()
})

// Miroir localStorage du champ visé par data-local-backup : chaque frappe
// est copiée localement, pour ne rien perdre si la base (ou le serveur)
// lâche pendant l'écriture. Indépendant de l'autosave serveur.
function initBackup() {
  var forms = document.querySelectorAll("form[data-local-backup]")
  if (!forms.length) return

  var BACKUP_PREFIX = "carnet:note-backup:"

  forms.forEach(function (form) {
    var input = document.querySelector(form.dataset.localBackup)
    if (!input) return

    var backupKey = BACKUP_PREFIX + form.action
    var serverUpdatedAt = form.dataset.serverUpdatedAt || null
    var restoreBar = null

    function readBackup() {
      try {
        var raw = window.localStorage.getItem(backupKey)
        if (!raw) return null
        var backup = JSON.parse(raw)
        if (typeof backup.text !== "string") return null
        return backup
      } catch (error) {
        return null
      }
    }

    function writeBackup() {
      try {
        window.localStorage.setItem(backupKey, JSON.stringify({
          text: input.value,
          savedAt: new Date().toISOString()
        }))
      } catch (error) {
        // localStorage indisponible (navigation privée, quota) : sans miroir local.
      }
    }

    function clearBackup() {
      try {
        window.localStorage.removeItem(backupKey)
      } catch (error) {
        // localStorage indisponible : rien à nettoyer.
      }
    }

    // Le miroir n'est proposé que s'il est plus récent que le contenu
    // enregistré côté serveur (sinon c'est lui qui est périmé, p.ex. la note
    // a été modifiée depuis sur un autre appareil).
    function backupIsRelevant(backup) {
      if (backup.text.trim() === "" || backup.text === input.value) return false
      if (serverUpdatedAt && backup.savedAt) {
        return new Date(backup.savedAt) > new Date(serverUpdatedAt)
      }
      return true
    }

    function backupDateLabel(backup) {
      var date = new Date(backup.savedAt)
      if (isNaN(date.getTime())) return ""
      return " (" + date.toLocaleString(undefined, { dateStyle: "short", timeStyle: "short" }) + ")"
    }

    function dismissRestoreBar() {
      if (!restoreBar) return
      restoreBar.remove()
      restoreBar = null
    }

    // Construction de l'interface : DOM seul, ni insertion ni comportement.
    function buildRestoreBar(backup) {
      var bar = document.createElement("div")
      bar.className = "alert alert-warning d-flex align-items-center gap-2 flex-wrap"
      bar.setAttribute("role", "status")

      var message = document.createElement("span")
      message.className = "me-auto"
      message.textContent = "Une sauvegarde locale de cette note" + backupDateLabel(backup) + " n'a pas été enregistrée en base."

      var restoreButton = document.createElement("button")
      restoreButton.type = "button"
      restoreButton.className = "btn btn-sm btn-warning"
      restoreButton.textContent = "Restaurer"

      var ignoreButton = document.createElement("button")
      ignoreButton.type = "button"
      ignoreButton.className = "btn btn-sm btn-outline-secondary"
      ignoreButton.textContent = "Ignorer"

      bar.appendChild(message)
      bar.appendChild(restoreButton)
      bar.appendChild(ignoreButton)

      return {
        bar: bar,
        restoreButton: restoreButton,
        ignoreButton: ignoreButton
      }
    }

    // Restauration : le miroir redevient le contenu du champ.
    function restoreFromBackup(backup) {
      input.value = backup.text
      // L'événement prévient les autres modules (l'autosave serveur, p.ex.).
      input.dispatchEvent(new Event("input", { bubbles: true }))
      input.focus()
    }

    // Orchestration : construire, insérer, câbler les actions.
    function offerRestore(backup) {
      var ui = buildRestoreBar(backup)
      restoreBar = ui.bar
      input.parentNode.insertBefore(ui.bar, input)

      ui.restoreButton.addEventListener("click", function () {
        dismissRestoreBar()
        restoreFromBackup(backup)
      })

      ui.ignoreButton.addEventListener("click", function () {
        dismissRestoreBar()
        clearBackup()
      })
    }

    var backup = readBackup()
    if (backup && backupIsRelevant(backup)) {
      offerRestore(backup)
    }

    input.addEventListener("input", function () {
      // La barre de restauration ne concerne que le contenu initial,
      // dès qu'on écrit elle est périmée (le miroir va suivre la saisie).
      dismissRestoreBar()
      writeBackup()
    })
  })
}
