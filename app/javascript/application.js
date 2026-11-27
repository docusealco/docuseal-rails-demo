import '@hotwired/turbo-rails'

import ClipboardCopy from 'elements/clipboard_copy'
import DownloadButton from 'elements/download_button'
import EmbedLoading from 'elements/embed_loading'
import FieldsRequired from 'elements/fields_required'
import SyncTemplate from 'elements/sync_template'

window.customElements.define('clipboard-copy', ClipboardCopy)
window.customElements.define('download-button', DownloadButton)
window.customElements.define('embed-loading', EmbedLoading)
window.customElements.define('fields-required', FieldsRequired)
window.customElements.define('sync-template', SyncTemplate)
