import '@hotwired/turbo-rails'

import ClipboardCopy from 'elements/clipboard_copy'
import DownloadButton from 'elements/download_button'
import ReloadOnComplete from 'elements/reload_on_complete'

window.customElements.define('clipboard-copy', ClipboardCopy)
window.customElements.define('download-button', DownloadButton)
window.customElements.define('reload-on-complete', ReloadOnComplete)
