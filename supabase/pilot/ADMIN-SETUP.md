# DoorGo Blank Pilot admin setup guide

Use this guide after you receive your business’s DoorGo URL and administrator account. For an internal pilot, confirm the banner says **DoorGo Blank Pilot — internal test only** and use fictional people and Jobs.

## 1. Set the name on Work Orders

Go to **Admin → Business Details**. Enter the business name as it should appear on the PDF, up to 80 characters, and select **Save Business Details**. The current name appears whenever a Work Order is generated, including for previously saved Jobs. This setting covers the Work Order heading.

## 2. Choose an order number format

In **Admin → DoorGo Numbering**, choose **DG-000001** or **1, 2, 3…**, then select **Save Numbering**. The change applies to future Jobs and keeps the existing sequence. New installations start at 1. A sequence can skip numbers after failed saves.

**Sales Order Number (optional)** accepts the reference issued by your ERP. Leave it blank to display the DoorGo number. In Jobs, use the **Sales Order** or **DoorGo reference** label and customer name to distinguish matching numbers.

## 3. Set up the shop

| Admin area | What to enter |
| --- | --- |
| **Staff & Capacity** | Select **Add Staff**. Enter each worker’s name and set their work role and capacity as appropriate. Use productive shop hours for the time they can spend making doors. Save and verify the worker appears in the list. |
| **Working Days** | Set **Effective From** and select the normal working days. Select **Save Working Days** and verify the current version. |
| **Sales staff** | Enable the staff members who should appear in the Job’s **Salesperson** list. Select **Save**. |
| **Shop Time** | Review the minutes DoorGo uses to estimate work by door type and operation. Enter your shop’s minutes, select **Save Shop Time**, and review the estimate on a test Job. |

Set up staff before choosing the sales roster so the names are available to select.

## 4. Check a Job from intake to Work Order

1. Open **+ New Job**. Enter a fictional customer and select a salesperson.
2. Choose **Interior** or **Exterior**, enter one standard door, and select **Add Door** or **Add Door & Next**.
3. Select **Save**. Note the DoorGo Job number. Return to **Jobs** and reopen that Job.
4. Confirm the customer, salesperson and door line. Add a short fictional Job note, save, and reopen to check that the note persisted.
5. From the saved editor, open **Documents → Preview** under Work Order. Check the current saved revision, business name, Job number and door details in the PDF. Use **Download PDF** if you need a local copy.

## What the pilot covers

The protected Blank Pilot currently supports administrator setup, Job entry and editing, the Glass Calculator, and generating a Work Order from a saved Job. Account provisioning is handled by the deployment owner. Calendar, Production Planning and outgoing Work Order email are unavailable in this pilot. Business address and logo, label-specific edits and physical output need separate acceptance before they are included in this guide.

Deployment owners can find the verified checkpoints and data isolation notes in the [pilot setup record](README.md).
