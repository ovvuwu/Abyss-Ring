extends RefCounted
const NAMES := ['The Awakening','Glass Orchard','Sunken Bells','Ash Stair','The Hollow Crown']
const ECHO := ['The water remembers my face. I do not.', 'Someone scratched my name off the stone.', 'That bell rang once before I fell.', 'I remember a hand letting go.', 'It was my hand. I opened the ring.']
const TINT := ['ffffff','ffe0c1','acdcff','ffb5a4','debfff']
# Each landing: gap, surface Y, length. Negative length marks a crystal bed.
const ROUTES := [
[[0,540,600],[90,515,410],[105,470,345],[115,530,390],[125,485,350],[120,430,345],[155,520,580]],
[[0,530,590],[125,470,330],[135,515,-700],[110,460,355],[155,490,355],[135,420,340],[170,510,-700],[130,470,535]],
[[0,510,570],[125,430,315],[170,530,280],[135,455,-660],[140,480,390],[155,420,260],[180,495,335],[155,440,-680],[165,530,550]],
[[0,550,540],[155,475,-670],[145,390,280],[185,465,300],[150,405,335],[185,525,-660],[155,445,265],[165,390,285],[195,510,-650],[150,450,540]],
[[0,545,550],[165,470,300],[170,405,-660],[195,515,270],[150,425,290],[185,480,365],[155,395,-650],[195,505,255],[160,430,265],[195,505,-645],[160,420,290],[190,510,620]]]
