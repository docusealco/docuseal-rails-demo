export default class extends HTMLElement {
  connectedCallback () {
    this.addEventListener('click', () => this.downloadFiles())
  }

  get button () {
    return this.querySelector('button')
  }

  downloadFiles () {
    if (this.button.disabled) return

    this.button.disabled = true

    fetch(this.dataset.src).then(async (response) => {
      if (response.ok) {
        await this.downloadUrls(await response.json())
      } else {
        alert('Failed to download files')
      }
    }).finally(() => {
      this.button.disabled = false
    })
  }

  downloadUrls (urls) {
    return urls.reduce((promise, url) => {
      return promise.then(() => fetch(url)).then(async (response) => {
        const blobUrl = URL.createObjectURL(await response.blob())
        const link = document.createElement('a')

        link.href = blobUrl
        link.setAttribute('download', decodeURI(url.split('/').pop()))

        link.click()

        URL.revokeObjectURL(blobUrl)
      })
    }, Promise.resolve())
  }
}
