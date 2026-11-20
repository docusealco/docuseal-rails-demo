export default class extends HTMLElement {
  connectedCallback () {
    this.addEventListener('submit', this.onSubmit)

    window.addEventListener('pageshow', this.onPageShow)
  }

  disconnectedCallback () {
    window.removeEventListener('pageshow', this.onPageShow)
  }

  onSubmit = (e) => {
    setTimeout(() => {
      if (e.submitter) e.submitter.disabled = true
    })
  }

  onPageShow = () => {
    this.querySelectorAll('button[disabled]').forEach((button) => (button.disabled = false))
  }
}
