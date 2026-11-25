export default class extends HTMLElement {
  connectedCallback () {
    const builder = document.querySelector('docuseal-builder')

    builder.addEventListener('load', (e) => this.toggle(e.detail))
    builder.addEventListener('change', (e) => this.toggle(e.detail))
  }

  toggle (template) {
    this.inert = template.fields.length === 0
  }
}
