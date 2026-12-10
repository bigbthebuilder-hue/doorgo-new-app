import {test,expect} from '@playwright/experimental-ct-react';
import {ShopTimeAllowancesHarness} from './ShopTimeAllowancesHarness';
test.use({viewport:{width:1600,height:900}});
test('actual Job Lines shows exact 320 minutes and shared rounded 5.25 hours for 16 eight-foot doors',async({mount})=>{
 const view=await mount(<ShopTimeAllowancesHarness/>);
 await expect(view.getByText('Shop Hours: 5.25 · Estimated',{exact:true})).toBeVisible();
 await view.getByText('Shop Time breakdown',{exact:true}).click();
 await expect(view.getByText(/8′ door allowance, per individual door 5 min.*Qty 16 · 320 min/)).toBeVisible();
});
