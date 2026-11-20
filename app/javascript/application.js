import '@hotwired/turbo-rails'

import ClipboardCopy from 'elements/clipboard_copy'
import DisableOnSubmit from 'elements/disable_on_submit'
import ReloadOnComplete from 'elements/reload_on_complete'

window.customElements.define('clipboard-copy', ClipboardCopy)
window.customElements.define('disable-on-submit', DisableOnSubmit)
window.customElements.define('reload-on-complete', ReloadOnComplete)
