import base from './playwright-calendar-permissions.config';
const config = { ...base, testMatch: '**/phone-calendar.spec.tsx', use: {...base.use,hasTouch:true} };

export default config;
