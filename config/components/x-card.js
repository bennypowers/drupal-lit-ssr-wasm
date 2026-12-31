import { LitElement, html, css } from 'lit';

class XCard extends LitElement {
    static properties = { heading: { type: String } };
    static styles = css`
        :host { display: block; border: 1px solid #d2d2d2; border-radius: 8px; background: #fff; }
        #header { padding: 16px 24px 0; font-weight: 600; }
        #body { padding: 16px 24px; }
        #footer { padding: 0 24px 16px; }
    `;
    render() {
        return html`
            <div id="header"><slot name="header"></slot></div>
            <div id="body"><slot></slot></div>
            <div id="footer"><slot name="footer"></slot></div>
        `;
    }
}
customElements.define('x-card', XCard);
