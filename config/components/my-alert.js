import { LitElement, html, css } from 'lit';

class MyAlert extends LitElement {
    static properties = {
        type: { type: String, reflect: true }
    };
    static styles = css`
        :host { display: block; padding: 1rem; border-radius: 8px; margin: 0.5rem 0; }
        :host([type="success"]) { background: #d4edda; color: #155724; }
        :host([type="error"])   { background: #f8d7da; color: #721c24; }
        :host([type="info"])    { background: #cce5ff; color: #004085; }
    `;
    constructor() { super(); this.type = 'info'; }
    render() { return html`<slot></slot>`; }
}
customElements.define('my-alert', MyAlert);
