export default class extends HTMLElement {
  connectedCallback () {
    this.querySelector('docuseal-form').addEventListener('completed', () => window.location.reload())
  }
}
