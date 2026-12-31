import { LitElement, html, css } from 'lit';

class XBadge extends LitElement {
    static properties = { state: { type: String, reflect: true } };
    static styles = css`
        :host { display: inline-block; }
        span { padding: 0.125em 0.5em; border-radius: 64px; font-size: 0.75rem; font-weight: 700; }
        :host([state="success"]) span { background: #3e8635; color: #fff; }
        :host([state="danger"])  span { background: #c9190b; color: #fff; }
        :host([state="info"])    span { background: #06c; color: #fff; }
    `;
    constructor() { super(); this.state = 'info'; }
    render() { return html`<span><slot></slot></span>`; }
}
customElements.define('x-badge', XBadge);
