## flow
PASS first launch shows onboarding
shot flow_01_onboarding
PASS auth page after onboarding
shot flow_02_register_filled
PASS registered and logged in (flow19245@example.com)
shot flow_03_home_no_plan
PASS no plan: connect opens the store
PASS store shows the order button
shot flow_04_store
PASS checkout page
shot flow_05_checkout
PASS order created -> pay page
diag after pay now: busy=0 payPage=1
shot flow_06_pay_qr
PASS mock marks the order paid
PASS app notices the payment
shot flow_07_paid
PASS subscription has a plan after paying
PASS nodes synced after paying (10)
catalog[flow after paying] enabled=true urls=[] panels=[https://api.example.com] doc=14 failed=false plans=4 group=1 active=true
PASS basic plan: premium nodes not in the config
PASS connected
shot flow_08_connected
PASS locked premium nodes listed (3)
shot flow_09_nodes_sheet
shot flow_10_unlock_sheet
PASS unlock -> checkout of the higher plan
shot flow_11_upgrade_checkout
PASS upgrade order paid
PASS upgrade payment noticed
PASS plan is now 高级版 (id 2)
PASS premium nodes in the synced config after upgrade
unlock event: (consumed or none)
shot flow_12_after_upgrade
PASS no locked nodes left after upgrade
shot flow_13_nodes_unlocked
shot flow_14_wide_home
shot flow_15_wide_store
shot flow_16_me
PASS logged out
PASS core stopped and nodes cleared on logout
PASS back on the login page
shot flow_17_logged_out
