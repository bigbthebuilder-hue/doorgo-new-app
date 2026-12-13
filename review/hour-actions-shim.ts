import {loadProductionHourReview as loadReview,loadHourProposalCapacity} from '../tests/desktop-shell/hour-review-actions-shim';
export {loadHourProposalCapacity};
export async function loadProductionHourReview(){document.documentElement.dataset.hourReviewRequests=String(Number(document.documentElement.dataset.hourReviewRequests??0)+1);return loadReview();}
