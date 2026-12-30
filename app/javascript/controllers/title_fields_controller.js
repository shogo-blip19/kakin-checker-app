import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["template", "list", "field", "button"]
  static values = { max: Number }

  connect() {
    this.toggleButton()
  }

  add() {
    if (this.fieldTargets.length >= this.maxValue) return

    // 0x2460 は「①」の文字番号。欄の数を足すと、次の丸数字になる
    const number = String.fromCodePoint(0x2460 + this.fieldTargets.length)
    const html = this.templateTarget.innerHTML
      .replaceAll("NEW_RECORD", Date.now())
      .replaceAll("NUMBER", number)

    this.listTarget.insertAdjacentHTML("beforeend", html)
    this.toggleButton()
  }

  toggleButton() {
    this.buttonTarget.hidden = this.fieldTargets.length >= this.maxValue
  }
}