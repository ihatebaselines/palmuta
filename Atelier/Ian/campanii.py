"""Accelerated campaign model. Run esantion.gd first (real deck and observer).
No UI, save files, or injected win rates. Simulates one streak, no NG+, no
duel retries. Chase and optional forest may be retried. Tarot resolution is
a reduced capacity model. Per-duel agent decisions are NOT a replay of Godot.
"""
from pathlib import Path
import numpy as np
from numba import njit,prange,set_num_threads
import json, csv, sys
folder=Path(__file__).parent
config=json.loads((folder/'esantion.json').read_text())
styles=['Ian + Mocan + viziune + Carafă','Agresiv','Defensiv','Economic','Fără investiții','Doar rang IV','Reflexe','Memorie perfectă']
levels=['Ușor','Greu','Ian']
set_num_threads(8)

@njit(cache=True)
def sprint(hard,skill):
    # 6 to 178 m, with a choice at the fence. Curves, glancing scrapes.
    # A failed run returns to the bathroom for the next attempt.
    rescued=False
    for attempt in range(6):
        gap=12.8
        for step in range(22 if rescued else 9):
            speed=7.85+.64*min(1.,max(0.,(step-5)/14.))+.43*hard
            speed*=min(1.,step*.8)
            gap=min(16.6 if hard else 21.4,gap+8.52*(.93+.055*skill)-speed)
            if np.random.random()<.14-.09*skill:gap-=np.random.uniform(1.,4.)
            if gap<3.36:break
        else:
            if rescued:return attempt+1
            # At the fence only rescuing Mocan opens this optional duel.
            # Approximate three successive hazards, then retry from the bathroom.
            rescued=True
            for obstacle in range(3):
                if np.random.random()<(.065+.025*hard)*(1.-skill):
                    rescued=False
                    break
    return 0

@njit(cache=True)
def duel(diff,seat,day,level,cap,styleslot,raw,vision,rank,stock,n,slots,reflex,params,sample,timing,hammer):
    me=21 if seat==2 else 0
    foe=9 if seat==2 else 0
    limit=params[0,seat]+(params[1,0] if diff==2 and seat!=7 else 0)
    if seat==7:limit+=8*day
    tolerance=1.-params[2,seat]*.01
    hand=np.empty(6,np.int64)
    ai=np.empty(6,np.int64)
    nc=6 if seat==7 else min(3+day,6)
    cups=np.empty(6,np.int64)
    bottles=np.empty(6,np.int64)
    nh=na=0
    income=0
    last=0
    immune=np.zeros(31,np.int64)
    seen=np.zeros(31,np.int64)
    curse=True
    power=0
    used=0
    sat,shift,low=timing[diff]
    boost=raw*sat/(sat+raw) if sat else raw
    for turn in range(1,51):
        ratio=foe/limit
        phase=diff==2 and ratio>.65
        p=np.random.random()
        if p<.125 and not (4<=last<=6):rule=np.random.randint(4,7)
        elif p<.54 and seat!=7:rule=0
        elif p>.981 and last!=11:rule=11
        elif p>.95 and last!=9:rule=9
        else:rule=(1,2,7,8,10,3)[np.random.randint(6)]
        last=rule
        water=np.random.randint(nc) if 4<=rule<=6 else -1
        for j in range(nc):
            c=stock[np.random.randint(n)]
            if turn==1 and j==0:c=20 if styleslot==0 else stock[0]
            bottles[j]=c
            x=params[3,c]+min(3,max(0,turn-4))
            if rule==2 or rule==11:x*=2 if rule==2 else 3
            if rule==5 or rule==8 or rule==9:x+=3 if rule==5 else 5 if rule==8 else 9
            if rule==6:x=15
            if j==water:x=-(6 if rule==4 else 9 if rule==5 else 5)
            cups[j]=x
        delay=sample[diff,seat,min(2,int(3*ratio)),np.random.randint(192)]
        heat=me/cap
        actual=reflex+np.random.normal(0,.058)
        if phase and seat==2 and np.random.random()<.13:actual+=.13
        window=max(.425 if diff==0 and seat==3 else low,max(.29 if diff==2 else .39,delay+boost+shift-.1*(rule==1))-.086*heat*heat)
        win=delay>0 and (delay>=.99 or actual<window)
        if phase and seat==0 and not win and np.random.random()<.16:cap=max(15,cap-5)
        if win and delay<1.5:income+=params[4,rule]
        know=nc if styleslot==7 else vision if win else 0
        water_known=vision>0 and win and water>=0
        guard=base=off=0
        if not win:
            base=(3,0,0,4,5,5,4,3)[seat]+int(ratio>.55 and seat!=1)
            if seat in (1,7):guard=3
        defence=0
        # Legal hand storage, limited by played cards, stamina thresholds & rank.
        cards=hand if win else ai
        left=nh if win else na
        budget=slots if win else 3 if diff==2 else 2 if diff else 1
        for i in range(left-1,-1,-1):
            c=cards[i]
            r=rank[c] if win else params[5,seat]+int(seat in (1,4,6) and ratio>=.46)
            alcohol=me if win else foe
            if budget<=0 or (win and styleslot==5 and r<4):continue
            if alcohol<max(0,params[6,c]-2*min(2,r-1)):continue
            heal=damage=shield=tax=0
            if c==0 or c==3 or c==19:
                if alcohol<22 and alcohol<(cap if win else limit)*.55:continue
                heal=(25 if r==4 else 20) if c==0 else 15 if c==3 else 25
                tax=0 if r==4 else 10-2*r
            elif c==20:
                damage=min(alcohol,26 if r==4 else 9+r*3)
                heal=damage
                tax=6 if r==4 else 7-r
            elif c==22:
                damage=5+2*(r-1) if r<4 else 18
                heal=4+r-1
            elif c in (1,2,10,14,15,8):
                if win:know+=nc if c==15 or r==4 else r+int(c==1)
                elif c==8:know=0
                else:guard+=1
                if c==15:income-=min(6,max(0,6-3*(r-1))) if win else 0
            elif c in (11,7,12,17,21,30):shield=4+3*r
            elif c==25:tax=0
            elif c in (9,24,26,6,27,5,13):damage=6+3*r
            elif c==23:shield=2
            elif c==18:income+=4 if win else 0
            else:continue
            if win:
                used+=1
                if phase and seat==6 and curse and heal and c!=20:
                    curse=False
                    heal=-heal
                if phase and seat==3 and damage:
                    immune[c]=max(0,immune[c]-max(0,turn-seen[c]-3))
                    damage=int(.5+damage*max(.25,1.-immune[c]*.2))
                    immune[c]=min(4,immune[c]+1)
                    seen[c]=turn
                if phase and seat==7 and budget==slots:know=0
                me=max(0,me-heal)
                cap=max(15,cap-tax)
                if c==25:limit=max(15,limit-5*r)
                foe+=damage
                defence+=shield
            else:
                foe=max(0,foe-heal)
                limit=max(15,limit-tax)
                if c==25:cap=max(15,cap-5*r)
                me+=damage
                guard+=shield
            budget-=1
            left-=1
            cards[i]=cards[left]
        if win:nh=left
        else:na=left
        if me>=cap or foe>=limit:return me<cap,income,turn,used
        # Partial tracking. Rival follows weak glasses and the player follows
        # memorised cups plus any public reveal. Picks are without replacement.
        chosen=other=-1
        for pick in range(2):
            ours=(pick==0)==win
            tracking=(.979 if nc<=4 else .94) if diff==2 else ((.09 if seat==2 else .25 if seat==1 else .53)+.13*diff)
            visible=min(nc,know+int(np.random.random()<.52)) if ours else (nc if np.random.random()<tracking else 1)
            # Players can follow the weakest original bottle even with no
            # magical reveal, as can the opponent. More attention when sober.
            if ours and np.random.random() < (.821+.28*(.34-reflex)-.1*heat):
                visible=nc
            best=999
            ix=np.random.randint(nc)
            for k in range(nc):
                j=(k+ix)%nc
                if j==chosen or j==other:continue
                if ours and water_known and water!=other:
                    chosen=water
                    break
                if visible<=0 and best<999:break
                value=cups[j]
                if ours and know and value<0:best=-100;chosen=j;break
                visible-=1
                # Prioritise a desired bottle when it was seen.
                if ours and styleslot==0 and bottles[j] in (0,20,22) and know:value-=5
                if value<best:
                    best=value
                    if ours:chosen=j
                    else:other=j
            if ours and chosen<0:chosen=(other+1)%nc
            if not ours and other<0:other=(chosen+1)%nc
        v=cups[chosen]
        me=max(0,me+(v if v<0 else max(0,v+base-defence)))
        v=cups[other]
        foe=max(0,foe+(v if v<0 else int(.5+max(0,v+params[10,diff]*win-guard)*tolerance))+(0 if win else hammer))
        if me>=cap or foe>=limit:return foe>=limit and (me<cap or win),income,turn,used
        if cups[chosen]>0:
            c=bottles[chosen]
            if c in (0,1,11) and np.random.random()>=.70:
                c=(1 if c!=1 else 0) if np.random.random()<.5 else (11 if c!=11 else 0)
            if nh==slots:
                income+=3
                if c in (0,20,22) or rank[c]>=3:hand[np.random.randint(nh)]=c
            else:
                hand[nh]=c
                nh+=1
        if cups[other]>0:
            if na>=min(6,2+day):na-=1
            c=bottles[other]
            if c in (0,1,11) and np.random.random()>=.70:
                c=(1 if c!=1 else 0) if np.random.random()<.5 else (11 if c!=11 else 0)
            ai[na]=c
            na+=1
    return False,income,50,used

@njit(cache=True,parallel=True)
def run(count,params,sample,timing,seed):
    totals=np.zeros((24,12),np.int64)
    for t in prange(24):
        diff=t//8
        style=t%8
        np.random.seed(seed+t*3049)
        for rep in range(count):
            stock=np.empty(31,np.int64)
            stock[0],stock[1],stock[2]=0,1,11
            n=3
            slots=2
            rank=np.ones(31,np.int64)
            money=52
            xp=0
            day=wins=art=speed=vision=boost=agility=hammer=0
            level=1
            skill=np.random.random()
            reflex=.235+.104*(1.-skill) if style!=6 else .215+.061*(1.-skill)
            if style==0:
                reflex-=.022 # experienced player
                money-=6 # three shots and a water carafe
                tries=sprint(diff>0,skill)
                totals[t,8]+=tries
                if not tries:continue
                stock[3],stock[4]=22,20
                n=5
            done=True
            # 3 shots -> bronze key -> fence -> rescue Mocan -> pledge again
            # -> house 21 -> Ian. Fight Mocan immediately after Matei.
            for step in range(6):
                if step==1 and style!=0:continue
                seat=(2,7,1,0,6,3)[step]
                if style!=4:
                    if step==0 and style in (0,7):
                        stock[n]=2
                        n+=1
                        money-=params[7,2]
                    if style==1 and step==0:
                        stock[n]=6
                        n+=1
                        money-=params[7,6]
                    if style==3 and step==0:
                        boost=12
                        money-=params[8,0]
                        xp+=25
                    if slots<4 and money>=20+(slots-2)*15 and step>0:
                        money-=20+(slots-2)*15
                        slots+=1
                        xp+=25
                    focus=6 if style==1 else 11 if style==2 else 0
                    for purchase in range(3):
                        level+=xp//100
                        xp%=100
                        cost=(16,34,60,0)[rank[focus]-1]
                        if cost>money or cost==0 or (rank[focus]==3 and level<5):break
                        xp+=50
                        money-=cost
                        rank[focus]+=1
                    if step==1 and style==0 and art==0 and money>=14:
                        art+=1
                        money-=14
                        xp+=25
                    if level>=3 and not vision and money>=params[8,3] and style in (0,2,7):
                        vision=1
                        money-=params[8,3]
                        xp+=25
                    if level>=4 and style==0 and not hammer and money>=params[8,4]:
                        hammer=6
                        money-=params[8,4]
                        xp+=25
                    if level>=6 and not speed and money>=params[8,6] and style!=2:
                        speed=1
                        money-=params[8,6]
                        xp+=25
                    if style==0 and agility<3 and money>=(14,27,42)[agility]:
                        xp+=25
                        money-=(14,27,42)[agility]
                        agility+=1
                    if art<5 and money>=(14,27,42,48,54)[art] and step>0:
                        xp+=25
                        money-=(14,27,42,48,54)[art]
                        art+=1
                    if step>=2 and style==0 and rank[20]<4:
                        cost=(16,34,60)[rank[20]-1]
                        if money>=cost and (rank[20]<3 or level>=5):
                            money-=cost
                            rank[20]+=1
                            xp+=50
                level=min(20,level+xp//100)
                xp%=100
                cap=80+art*3+(3*wins+2*(level-1-day) if diff==0 else 2*(level-1))
                raw=.18*speed+.035*agility+.004*(level-1)
                win,cash,turns,plays=duel(diff,seat,day,level,cap,style,raw,vision,rank,stock,n,slots,reflex,params,sample,timing,hammer)
                totals[t,9]+=turns
                totals[t,10]+=plays
                if not win:
                    done=False
                    break
                totals[t,step]+=1
                wins+=1
                money+=params[9,seat]+cash
                if style!=4 and seat!=7:
                    money+=15
                    xp+=25
                if seat==7:
                    xp+=25
                    continue
                money+=boost
                day+=1
                level+=1
                stock[n]=(25,24,23,27,28,30,26,22)[seat]
                n+=1
                if seat==6:
                    stock[n]=21
                    n+=1
            if done and money>=100:
                totals[t,6]+=1
                totals[t,7]+=money-100
                totals[t,11]+=int(rank[0]==4)
    return totals

if __name__=='__main__':
    count=int(sys.argv[1]) if len(sys.argv)>1 else 100000
    params=np.zeros((11,31),np.int64)
    params[10,:3]=config["palm"]
    for i,k in enumerate(['limit','ian','tolerance','dose','bonus','ai_rank','minimum','cost','sins','prize']):
        a=np.atleast_1d(config[k])
        params[i,:len(a)]=a
    timing=np.asarray([config[k] for k in ['sat','shift','floor']]).T.copy()
    if len(sys.argv)>2:
        timing[:,1]=[float(x) for x in sys.argv[2:5]]

    samples=np.array(config['slaps'])
    results=run(count,params,samples,timing,17071)
    print('wins /',count, np.round(100.*results[:,6].reshape(3,8)/count,3))
    print('by checkpoint, route then no purchases',np.round(results[[0,4,8,12,16,20],:6]*100./count,3))
    print('campaigns',24*count,'hands',results[:,9].sum(),'plays',results[:,10].sum())
    if count>=100000 and len(sys.argv)<=2:
        with (folder/'campanii.csv').open('w',encoding='utf-8',newline='') as f:
            w=csv.writer(f)
            w.writerow(['Dificultate','Stil','Start','Matei','Mocan (opțional)','Robi','Nicu','Cipri','Bora','Bilet','Lei rămași total','Fugi','Mâini','Taroturi','Carafa IV la sosire','Succes %'])
            for i,row in enumerate(results):
                w.writerow([levels[i//8],styles[i%8],count,*row,round(row[6]*100/count,4)])

