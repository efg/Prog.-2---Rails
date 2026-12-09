import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["count"]

  connect() {
    this.value = 0
  }

  increment() {
    this.value += 1
  }

  get value() {
    return parseInt(this.countTarget.textContent, 10)
  }

  set value(number) {
    this.countTarget.textContent = number
  }
}
