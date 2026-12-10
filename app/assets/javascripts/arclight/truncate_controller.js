import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ['content']

  connect() {
    // truncation occurred if the full (scrollable) content height exceeds the
    // observed (line-clamped) height. Measuring the content element itself,
    // rather than its child elements, accounts for bare text nodes (e.g. an abstract).
    const truncated = this.contentTarget.scrollHeight > this.contentTarget.clientHeight
    this.element.classList.toggle('truncated', truncated)
  }

  trigger(event) {
    const button = event.currentTarget
    const expanded = button.getAttribute('aria-expanded') !== 'true'
    button.setAttribute('aria-expanded', String(expanded))

    this.element.classList.toggle('expanded')
  }
}
