extends RefCounted
const NAMES := ['Cell Thirteen','The Vigil','Sunken Bells','Ash Stair','The Hollow Crown']
const ECHO := ['The lock was broken from the inside.', 'The wardens still know my name.', 'That bell rang once before I fell.', 'I remember a hand letting go.', 'It was my hand. I opened the ring.']
const TINT := ['ffffff','ffdab9','a9defd','ffb491','dbcaff']
# Gap, floor height, length, optional beat. A landing never carries two threats.
const ROUTES := [
[[0,540,985],[75,535,494],[115,465,370],[130,405,350],[175,525,590],[125,485,760,'spike'],[140,410,400],[170,495,680]],
[[0,520,900,'eye'],[120,465,395],[165,520,780,'eye'],[140,440,340],[160,510,490],[125,420,760,'spike'],[190,525,750,'eye'],[160,450,380],[210,490,640]],
[[0,530,670],[105,500,365,'lift'],[120,460,530],[145,510,735,'spike'],[145,420,430],[185,515,545],[145,480,340,'lift'],[170,510,760,'eye'],[165,440,350],[195,530,630]],
[[0,540,630],[160,460,735,'eye'],[145,380,355],[200,495,340,'lift'],[175,445,720,'spike'],[160,365,475],[220,520,730,'eye'],[155,440,365],[175,410,330,'lift'],[220,525,735,'spike'],[170,440,620]],
[[0,545,650],[175,455,360],[185,420,330,'lift'],[215,525,735,'eye'],[165,425,355],[210,495,730,'spike'],[150,410,490],[220,535,340,'lift'],[170,475,750,'eye'],[170,385,340],[225,505,730,'spike'],[185,470,350,'lift'],[200,525,625]]]
