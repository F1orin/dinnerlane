import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "list"]

  connect() {
    this.abortController = null
    this.inputTarget.focus()
  }

  search() {
    const query = this.inputTarget.value.trim()

    if (!query) {
      this.clearOptions()
      return
    }

    this.abortController?.abort()
    this.abortController = new AbortController()

    fetch(`/recipes/ingredient_autocomplete?q=${encodeURIComponent(query)}`, {
      headers: { "Accept": "application/json" },
      signal: this.abortController.signal
    })
      .then(response => response.json())
      .then(names => this.renderOptions(names))
      .catch(error => {
        if (error.name !== "AbortError") {
          console.error(error)
        }
      })
  }

  renderOptions(names) {
    this.listTarget.innerHTML = names
      .map(name => `<option value="${name}"></option>`)
      .join("")
  }

  clearOptions() {
    this.listTarget.innerHTML = ""
  }
}
