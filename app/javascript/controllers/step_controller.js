import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="step"
export default class extends Controller {
  static targets = ["panel", "subtitle", "form", "amount", "password", "confirmation"]
  static values = { index: Number, mismatchMessage: String }

  next() {
    if (this.currentPanelIsValid()) {
      this.indexValue = this.indexValue + 1
    }
  }

  back() {
    this.indexValue = this.indexValue - 1
  }

  // 欄から離れたとき：その欄のエラーを、はじめて表示する
  touch(event) {
    const input = event.target
    input.dataset.touched = "true"
    this.checkConfirmation()
    this.showError(input)
  }

  // 入力するたび：一度表示した欄は、リアルタイムで更新する
  revalidate(event) {
    const input = event.target
    this.checkConfirmation()
    if (input.dataset.touched) this.showError(input)

    // パスワードを直したら、確認用の表示も更新する
    if (this.hasPasswordTarget && this.hasConfirmationTarget &&
        input === this.passwordTarget && this.confirmationTarget.dataset.touched) {
      this.showError(this.confirmationTarget)
    }
  }

  indexValueChanged() {
    this.showCurrentPanel()
    this.updateSubtitle()
  }

  showCurrentPanel() {
    this.panelTargets.forEach((panel, index) => {
      panel.classList.toggle("hidden", index !== this.indexValue)
    })
  }

  updateSubtitle() {
    const panel = this.panelTargets[this.indexValue]
    if (!panel) return

    const total = this.panelTargets.length
    this.subtitleTarget.textContent = `Step ${this.indexValue + 1}/${total} - ${panel.dataset.stepTitle}`
  }

  currentPanelIsValid() {
    const currentPanel = this.panelTargets[this.indexValue]
    const inputs = Array.from(currentPanel.querySelectorAll("input"))

    // 先に「一致」の確認を済ませ、すべての欄のエラーを表示する
    this.checkConfirmation()
    inputs.forEach((input) => {
      input.dataset.touched = "true"
      this.showError(input)
    })

    const invalidInput = inputs.find((input) => !input.checkValidity())
    if (invalidInput) {
      invalidInput.reportValidity()
      return false
    }
    return true
  }

  // 確認用パスワードが、パスワードと一致するかを、ブラウザの確認の仕組みに教える
  checkConfirmation() {
    if (!this.hasPasswordTarget || !this.hasConfirmationTarget) return

    const confirmation = this.confirmationTarget.value
    const mismatch = confirmation !== "" && confirmation !== this.passwordTarget.value
    this.confirmationTarget.setCustomValidity(mismatch ? this.mismatchMessageValue : "")
  }

  // その欄のエラー（ブラウザが持っているメッセージ）を、欄の下の文字として表示する
  showError(input) {
    const error = input.closest("[data-field]")?.querySelector("[data-error]")
    if (!error) return

    const message = input.validationMessage
    error.textContent = message
    error.classList.toggle("hidden", message === "")
    input.setAttribute("aria-invalid", message === "" ? "false" : "true")
  }
}