import { LightningElement, api } from 'lwc';

export default class P11Flow extends LightningElement {
    @api flowName;

    get allowedFlow() {
        return ['P11_CreateCase', 'P11_WorkCase', 'P11_Supervision'].includes(this.flowName)
            ? this.flowName : undefined;
    }
}
