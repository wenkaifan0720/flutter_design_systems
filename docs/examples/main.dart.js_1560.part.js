((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A2,Aj,Ak,Y,Al,A3,G,A4,Am,An,Ao,Ap,Aq,Ar,As,At,Au,Av,A5,Aw,V,Ax,A={cKK:function cKK(d,e,f,g,h){var _=this
_.bQ=d
_.bK=e
_.c8=f
_.cC=null
_.A$=g
_.b=_.dy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=h
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},fNK:function fNK(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cKX:function cKX(){},c1J:function c1J(){},crn:function crn(d,e,f){this.e=d
this.c=e
this.a=f},
mWF(d){var x,w,v,u,t,s=null,r=T.x5(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).b4(q)
w=new E.e(d.a.c.b.b).mu(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).b4(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=K.e8
break A}t=K.f2
break A}r=A.mlI(u,v?s:new E.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).b4(o)
u=new E.e(d.a.c.b.b).mu(o)
return B.a([r,A.mlI(s,s,new E.e(d.a.c.b.b).ql(n),w,s,x,u)],y.cl)},
nD8(d){var x,w,v,u=null,t=d.a.c.glI().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pF(x.gpX(),t)
x=A.mlI(u,u,new E.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
mWk(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=T.x3(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).gkP()
s=T.x4(s)
return B.i(B.a([D.aYr(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),D.cxE(new D.bvU(t.c,t.a,t.b,p,0,60,r,s,x),x,I.b7,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
mVN(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glI().length,n=d.a,m=d.c
if(o===0){o=new E.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=D.bE(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.bC():m).b.f,w,w,w,w,w))}else{o=new E.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=D.bE(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.bC():m).b.f,w,w,w,w,w)
n=d.a.c
m=new E.e(n.b.b).j(v,u,t,s)
n=T.x1(n)
x=d.a.c
C.d.D(p,B.a([o,new D.bwe(n,m,new A.jEZ(d),new E.e(x.b.b).gkP(),T.x2(x),e,w)],q))}p=B.i(p,C.k,w,C.b,C.j,12,C.c)
return B.i(B.a([D.aYr(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),D.cxE(p,w,I.b7,w)],q),C.k,w,C.b,C.j,0,C.c)},
nGn(d){var x=null
return AY.ww(B.J(x,x,x,B.uf(C.n,x,d.f,C.e4,B.vh(),new A.kEE(d),x,x,C.jm,!1,x,C.jA),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kEF(d),y.H)},
nFU(d){return new A.kyW(d)},
mXV(d){var x
d.e.fX(I.dt)
x=d.a.c
new A.kAc().$1(x.c)
x.X()},
nG8(d){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gjD(),j=J.hh(d.a.c.z.a[3])&&l.go6()
m=d.a.c
x=m.b.b
w=B.d(new E.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=y.p
u=D.aYy(B.a([D.f4I(B5.uC,n,m.gea(),n,new E.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.gj2()],v),n,w)
w=d.a.c.b.b
w=B.a([D.mIs(d.e,new E.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.kC1(d),new E.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aH(new A.kC2(d,l),n)],v)
if(l.gj8()>0){m=B.a([],v)
x=l.a
if(x!==M.fu)m.push(D.mIh(B.d(new E.e(d.a.c.b.b).uv(x),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.kC3(d),!0))
for(x=l.d,x=x.gaR(x);x.B();){t=x.gF()
m.push(new D.a1L(new B.O(d.a.c.ci(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.kC4(d,t),n))}for(x=l.e,x=x.gaR(x);x.B();){t=x.gF()
m.push(new D.a1L(new B.O(d.a.c.d6(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.kC5(d,t),n))}w.push(Ag.i2(m,I.au,8,8))}if(d.a.c.e)w.push(A.nEV(d))
m=d.a
if(j){x=m.c
t=new E.e(x.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
s=t
t=x
x=s}else{x=m.c
t=new E.e(x.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
s=t
t=x
x=s}x=B.d(x,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
t=t.b
if(j){m.toString
m=new E.e(t.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{m.toString
m=new E.e(t.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}m=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=B.a([],v)
if(j){t=A.nFU(d)
v.push(D.kc(B.d(new E.e(d.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,t))}r=D.apH(v,n,m,N.EO,x)
m=d.a.c
if(m.y!==M.ex){x=B.aM(w,y.l)
x.push(d.kA(new A.kC6(r)))
return D.mlG(A.apC(B.i(x,C.k,n,C.b,C.j,12,C.c),n,!1,!0,u),m.gea())}m=d.c
m.toString
q=B.a4(m,n,y.w).w
m=q.a.a
if(m>=1024)p=32
else p=m>=600?24:16
m=d.c
m.toString
m=D.bE(m)
if(m==null)m=$.bC()
x=d.c
x.toString
x=D.bE(x)
if(x==null)x=$.bC()
o=D.it(m.a,x.d.a.d)
x=d.c
x.toString
x=D.bE(x)
m=(x==null?$.bC():x).d.a.d
x=d.a.c
return D.mlG(A.apC(new G.a6(new A.kC7(p,d,q,w,k,r,o,new B.aB(m,m)),n),n,!0,!1,u),x.gea())},
nEV(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.mXv(d,V.fR(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.f6M(B.d(new E.e(m.b.b).oS(V.fR(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,N.JL),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bg(I.L,B.a([m,D.F7(Aj.uB,p,x.goR(),p,new E.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.aA,C.x,I.L,8,8,p)
m=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.E)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mG(o)
q.D(0,r.d)
r=new V.lP(q,u).gag(0)===0?p:s.d
v.push(new D.Jv(s.a,r,s.e,p))}return F.bg(I.f3,B.a([x,D.mlA(!0,v,m)],w),I.aA,C.x,I.L,8,8,p)},
nF7(d,e){var x,w,v,u,t,s,r=null,q=e.a,p=y.N,o=B.ct([q],p),n=d.a.c
if(n.e)x=V.fR(n.d,p).a.k(0,q)
else{p=n.as
x=(p==null?r:p.b.a)===q}p=d.a.c
if(p.e)p=B.b2(x?An.rV:Ac.oR,r,r,r,r,r,r,r,r,r,r,r,r,r)
else p=new B.a2(!0,new D.Dd(p.d6(e.e),r,32,r,r),r)
n=d.a.c
w=B.d(E.b_(e.b,n.b.b),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
n=n.ci(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
t=D.yx(!1,p,new A.kub(d,e),x,!1,r,B.d(n+u+new E.e(v).hP(e.f),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),w,r,r)
p=d.a
if(e.y){n=p.c
w=new E.e(n.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
s=w
w=n
n=s}else{n=p.c
w=new E.e(n.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=w
w=n
n=s}n=B.d(n,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
v=B.b2(R.cM,r,r,r,r,r,r,r,r,r,r,r,r,r)
p.toString
w=B.a([F.Q(D.mIv(t,B.a([new D.Mr(n,new A.kuc(d,o,e),v,!1),new D.Mr(B.d(new E.e(w.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),new A.kud(d,o),B.b2(Af.n6,r,r,r,r,r,r,r,r,r,r,r,r,r),!0)],y.ad)),1)],y.p)
if(!d.a.c.e)w.push(new B.n(AU.mp,A.nFg(d,o,q),r))
return F.C(w,C.h,r,C.b,C.j,0,r,r)},
mXv(d,e){var x,w,v,u=null,t=e.gfa(e)&&J.nk(d.a.c.z.a[3],new A.ktc(e)).cI(0,new A.kte()),s=d.a
if(t){x=s.c
w=new E.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=s.c
w=new E.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=D.cxR(B.b2(R.cM,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,x,new A.ktf(d,e,t))
s.toString
w=w.b.b
s=B.d(new E.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
s=D.cxR(B.b2(AT.EY,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,s,new A.ktg(d,e))
w=B.d(new E.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
return B.a([x,s,D.cxR(B.b2(Af.n6,u,u,u,u,u,u,u,u,u,u,u,u,u),!0,w,new A.kth(d,e))],y.G)},
nFg(d,e,f){var x=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.mIo(!0,new A.kuR(d,f),A.mXv(d,e),x)},
bhA(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$bhA=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cR(),$async$bhA)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$bhA,w)},
mXL(d,e){return A.bhA(d,e,new A.kA_(d,e))},
e_J(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e_J=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mtH(null,new A.kzK(d),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e_J)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bhA(d,e,new A.kzv(d,e,u)),$async$e_J)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e_J,w)},
kv9(d){return A.nFr(d)},
nFr(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kv9=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u={}
t=d.a.c
s=t.c
u.a=s.a
u.b=s.b
u.c=s.d
u.d=s.e
v=d.c
v.toString
t=t.b.b
x=2
return B.ae(A.mtH(new A.kxk(u,d),new A.kx6(u,d),new E.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new E.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kv9)
case 2:return B.ao(null,w)}})
return B.ap($async$kv9,w)},
nFG(d){return new A.kyF(d)},
nM_(d){return new G.a6(new A.ljs(d),null)},
mtH(d,e,f,g,h,i){var x,w,v=null
if(B.a4(g,C.af,y.w).w.a.a<600){x=B.d(h,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=d==null?v:new A.lqJ(d,i)
return D.ed9(new A.lqK(e),g,w,x,i)}return D.mcy(new A.lqL(d,h,e,f,i),g,i)},
nHd(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=A9.eS[x]
v=new E.e(d.a.c.b.b)
q.push(new B.O([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.mlK(new A.kPu(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.aYy(B.a([d.gj2()],r),t,q)
r=d.c
r.toString
r=B.a4(r,C.af,y.w).w
return A.apC(A.mrw(d,d.kA(new A.kPv(u,d,s))),t,r.a.a>=1024,!0,q)},
mYh(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qN(w.Q)
w=d.a.c.b.b
return F.C(B.a([D.F7(Ap.F0,x,new A.kJW(d),x,new E.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.Q(B.J(x,x,x,new B.a2(!0,new G.a6(new A.kJX(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.F7(Aq.RS,x,new A.kJY(d),x,new E.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
nGH(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
a4.toString
a4=D.bE(a4)
if(a4==null)a4=$.bC()
x=a5.a.c
w=x.Q
v=x.n2(w)
x=a5.c
x.toString
x=B.U(x,C.A)
x=x==null?a3:x.gT()
u=(x==null?C.w:x).a7(1)>=1.6
if(v.length===0)return D.apH(C.aE,Av.rW,a3,N.EO,B.d(new E.e(a5.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))
x=a5.a.c.pQ(w,a6)
t=B.a([],y.u)
for(s=a5.a.c.nE(w),r=s.length,q=y.p,p=y.R,a4=a4.a.dx,o=0;o<s.length;s.length===r||(0,B.H)(s),++o){n=s[o]
m=new E.e(a5.a.c.b.b).oc(n)
if(u)l="\n"
else l=a5.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).b4(k.hD(w)[B.b8(n)-1])
l=B.a([new B.bQ(l+k,a3,a3,C.a2,a3,a3,a3,a3,a3,a3,new B.aC(!0,a4,a3,a3,a3,a3,a3,C.aF,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],q)
for(j=C.d.gaR(v),i=new B.ma(j,new A.kJn(n));i.B();){h=j.gF()
g=a5.a.c.b.b
f=h.a
e=E.b_(f[3],g)
g=new E.e(g).h2(f[5])
d=new E.e(a5.a.c.b.b).h2(f[1])
a0=a5.a.c
a1=a0.b.b===H.ao?"\u060c ":" \xb7 "
a0=a0.ci(f[4])
a2=u?"\n"+new E.e(a5.a.c.b.b).b4(f[1]-f[5]):""
f=u?a3:new B.O(new E.e(a5.a.c.b.b).b4(f[1]-f[5]),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
k.push(new D.C1(new B.O(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.O(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,a3,f,a3,!1,a3,!1,a3,a3))}t.push(new D.Ml(new B.O(a3,new B.bQ(m,l,a3,C.a2,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.i(k,C.k,a3,C.b,C.j,0,C.c),!1,a3,n,a3))}return D.mId(t,x,Bc.dL,!0,new A.kJo(a5,w),y.k)},
kKs(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kKs=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mtH(new A.kKL(d,u),new A.kKM(d,u),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$kKs)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.mcC(t,B.d(new E.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ao(null,w)}})
return B.ap($async$kKs,w)},
mYq(d){return new A.kLf(d)},
nGR(d){return new A.kLp(d)},
kOx(d){var x=0,w=B.aq(y.H),v
var $async$kOx=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(D.mcy(new A.kOY(d),v,y.y),$async$kOx)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fm(H.bm)}return B.ao(null,w)}})
return B.ap($async$kOx,w)},
nH1(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.kOl(),a7=new E.e(a5.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
a4=a4.d6("maya")
x=B.d(a8.a.c.d6("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.yx(!1,new D.Dd(a4,g,32,g,g),g,!1,g,g,B.d(new E.e(w).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g)
w=B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.F9(B.a([x,D.yx(!0,B_.F4,A.nGR(a8),!1,!1,g,g,w,g,g)],a4),g,a7,g)
a7=a8.a.c.b.b
w=new E.e(a7).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a7=new E.e(a7).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.Z)
for(t=y.V,s=0;s<3;++s){r=M.iO[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.qW(r,new B.O([q.j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.aYt(u,a7,new A.kNB(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.n
x=B.a([new D.qW(0,B.d(new E.e(x).j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.cT)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.dI(C.i.a4(o*100))
l=m+"%"
x.push(new D.qW(o,new B.O(n.j(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.aYt(x,u,new A.kNC(a5),t,y.i))
u=new E.e(a8.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.a)
for(p=y.q,s=0;s<4;++s){k=H.ik[s]
q.push(new D.qW(k,new B.O(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.aYt(q,u,new A.kNE(a5),t,y.aa))
t=a8.a.c.b.b
q=D.apy(new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),!0)
p=a5.c
n=new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.J
j=D.F9(B.a([a7,x,u,a6.$1(B.i(B.a([q,D.mlH(!0,new A.kNF(a5),B.a([new D.Dh(!1,B.d(new E.e(t).j(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.Dh(!0,B.d(new E.e(t).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.Q),p,n,y.y)],a4),C.k,g,C.b,C.j,5,C.c))],a4),0,w,g)
w=a8.a.c.b.b
n=new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3)
p=a5.e
i=D.F9(B.a([a6.$1(D.mIr(new A.kNG(a8),5,60,5,new A.kNH(a5),new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n,g)
n=a8.a.c.b.b
p=new E.e(n).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
h=D.F9(B.a([D.yx(!1,Ax.wv,g,!1,g,g,g,B.d(new E.e(n).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g)],a4),g,p,g)
p=B.d(new E.e(a8.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.aYy(B.a([a8.gj2()],a4),g,p)
a4=a8.c
a4.toString
a4=B.a4(a4,C.af,y.w).w
return A.apC(A.mrw(a8,new G.a6(new A.kNI(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
mYZ(d){var x=d.c
x.toString
x=B.U(x,C.A)
x=x==null?null:x.gT()
if((x==null?C.w:x).a7(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
nJG(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.aYy(B.a([D.F7(B6.Bo,x,d.giz(),x,new E.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.cp(d.gj2(),d.z)],y.p),x,v)
w=d.c
w.toString
w=B.a4(w,C.af,y.w).w
return A.apC(A.mrw(d,d.kA(new A.l3K(d))),x,w.a.a>=1024,!0,v)},
mrw(d,e){var x,w,v,u=null,t=d.c
t.toString
x=y.w
if(!(B.a4(t,C.af,x).w.a.a>=1024))return e
t=d.c
t.toString
w=B.a4(t,u,x).w
x=w.a.a
if(x>=1024)v=32
else v=x>=600?24:16
return new B.a7(C.N,u,1,new B.t(new B.E(0,1136+2*v,0,1/0),new B.n(new B.K(v,24,v,32+w.r.d),e,u),u),u)},
nIx(d,e,f,g){var x,w=null,v=new A.kWo(d),u=new A.kWp(),t=e.e
t.toString
t=D.aYr(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
x=f.e
x.toString
return B.i(B.a([u.$2(t,D.aYr(B.d(x,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))),u.$3$level(B.jO(v.$1(e),d.x,w,w),v.$1(f),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
nIU(d,e){var x,w,v,u=null,t=d.c
t.toString
x=D.bE(t)
if(x==null)x=$.bC()
t=d.c
t.toString
w=B.aD(t,!0)
t=D.bE(t)
t=(t==null?$.bC():t).w.gnI()
v=d.c
v.toString
v=D.bE(v)
return w.dX(O.vK(u,u,x.a.k4,u,u,new A.kXd(x,e),u,u,!0,u,1,!1,new O.ce(t.a,(v==null?$.bC():v).w.gnI().b),u,u,u,1400,y.N))},
nJ7(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jA("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj9()
v=B.aO(w).l("aV<1>")
u=B.aM(new B.aV(w,new A.kYe(j),v),v.l("b4.E"))
w=d.c
w.toString
w=D.bE(w)
t=(w==null?$.bC():w).a
w=d.c
w.toString
w=D.bE(w)
s=(w==null?$.bC():w).b
r=B.iB(d.a.c.z.a[0])
w=d.c
w.toString
w=B.U(w,C.A)
w=w==null?l:w.gT()
q=(w==null?C.w:w).a7(1)
w=new A.kXQ(d,j,s,x,t)
v=d.c
v.toString
v=D.bE(v)
v=D.it(t,(v==null?$.bC():v).d.a.d)
p=d.a.c.b.b===H.ao?1:2.5
o=C.i.H(q,1,1.35)
p=B.ez(B.bi(new D.jW(l,x?D.wn(t,l):D.it(t,l),l,l),10*o,AK.nj),new B.q(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.cy:t.dx
m=y.p
n=F.C(B.a([p,new F.au(1,C.S,B.d(o,AL.mT,l,l,l,l,l,l,l,l,s.e.u(n),l,l,l,l,l),l)],m),C.h,l,C.b,C.j,8,l,l)
p=i==null?l:i.a
o=d.c
o.toString
o=O.bP(o)!==K.a8?C.ad:AF.j9
p=B.a([n,O.fp(new A.kYf(x,d,i,s),l,C.dN,o,new G.ax(p,y.cb),l,new B.jy(t.dx,t.db),y.d1)],m)
if(x)p.push(B.d(d.a.c.ci(i.d)+A.mYZ(d)+new E.e(d.a.c.b.b).oT(j.a),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))
else{if(r!=null){o=r.a
o=o[1]===H.lL&&o[3]==="maya"}else o=!1
if(o){o=d.a.c
p.push(B.d(new E.e(o.b.b).lv(r,o.d6(r.a[3])),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}p=B.i(p,C.k,l,C.b,C.j,4,C.c)
o=d.a
if(k)k=w.$1(o.c.a.e.$0())
else{k=o.c.jG(C.eB)
k=P.lz(new A.kYg(w),d.a.c.a.e.$0(),k,y.k)}return new G.a6(new A.kYi(q,d,u,new A.kYG(x,d,q,u,t),x,new D.fr(v,new B.n(A2.o6,B.i(B.a([p,k],m),C.k,l,C.cO,C.j,8,C.c),l),AI.lJ)),M.j2)},
nJq(d){var x,w=$.dz(),v=B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0),u=d.a.c.jc(v),t=d.a.c.hD(v)
w=d.c
w.toString
w=D.bE(w)
if(w==null)w=$.bC()
x=d.c
x.toString
x=D.bE(x)
if(x==null)x=$.bC()
return new G.a6(new A.l_Q(d,u,t,new A.l_W(w.a,x.b)),null)},
nIO(d,e){var x,w,v,u,t=null,s=d.a.c,r=s.z.a[4]
r=r==null?t:r.b
x=e.a
w=r===x
v=s.ci(e.d)
u=w?v+A.mYZ(d)+new E.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
return O.bL(t,!1,new A.kWL(d,e,u,w),e.y,t,!0,t,!0,t,t,!1,new G.ax("plan-"+x,y.O),!0,C.r,!1,t,t,t,new A.kWM(d,e),t,K.er,!1,t,E.b_(e.b,d.a.c.b.b)+", "+u,t,t,t,t)},
m94(d){var x=0,w=B.aq(y.l),v
var $async$m94=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(D.n9N(),$async$m94)
case 3:v=new A.bHF(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$m94,w)},
mtS(d){return AA.B_(new A.lrr(d),C.ad,null,C.ad,y.H)},
bQa:function bQa(d,e,f){this.c=d
this.d=e
this.a=f},
bQq:function bQq(){var _=this
_.e=_.d=$
_.c=_.a=null},
i8q:function i8q(d){this.a=d},
i8r:function i8r(d){this.a=d},
i8Y:function i8Y(d){this.a=d},
i8Z:function i8Z(d){this.a=d},
idI:function idI(d,e){this.a=d
this.b=e},
id7:function id7(d,e,f){this.a=d
this.b=e
this.c=f},
i9S:function i9S(d){this.a=d},
icN:function icN(d){this.a=d},
icO:function icO(d,e){this.a=d
this.b=e},
icP:function icP(d,e){this.a=d
this.b=e},
i9R:function i9R(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
i9s:function i9s(d,e){this.a=d
this.b=e},
i9t:function i9t(d,e){this.a=d
this.b=e},
icQ:function icQ(d,e){this.a=d
this.b=e},
icR:function icR(d,e){this.a=d
this.b=e},
icS:function icS(d,e){this.a=d
this.b=e},
icT:function icT(d,e){this.a=d
this.b=e},
icU:function icU(d,e){this.a=d
this.b=e},
i9Q:function i9Q(d){this.a=d},
bNA:function bNA(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
hOJ:function hOJ(d,e){this.a=d
this.b=e},
hOm:function hOm(d,e){this.a=d
this.b=e},
hOe:function hOe(d,e){this.a=d
this.b=e},
hNZ:function hNZ(d,e){this.a=d
this.b=e},
hNY:function hNY(d,e){this.a=d
this.b=e},
hO_:function hO_(d,e){this.a=d
this.b=e},
jEZ:function jEZ(d){this.a=d},
kEF:function kEF(d){this.a=d},
kEE:function kEE(d){this.a=d},
kEv:function kEv(d){this.a=d},
kEi:function kEi(d){this.a=d},
kE5:function kE5(d){this.a=d},
kDp:function kDp(d){this.a=d},
kDo:function kDo(d,e){this.a=d
this.b=e},
kDm:function kDm(){},
kDk:function kDk(d,e){this.a=d
this.b=e},
kCS:function kCS(d,e){this.a=d
this.b=e},
kDn:function kDn(d){this.a=d},
kyW:function kyW(d){this.a=d},
kAc:function kAc(){},
kC1:function kC1(d){this.a=d},
kAN:function kAN(d){this.a=d},
kC2:function kC2(d,e){this.a=d
this.b=e},
kAM:function kAM(d){this.a=d},
kC3:function kC3(d){this.a=d},
kAK:function kAK(){},
kC4:function kC4(d,e){this.a=d
this.b=e},
kAJ:function kAJ(d){this.a=d},
kC5:function kC5(d,e){this.a=d
this.b=e},
kAI:function kAI(d){this.a=d},
kC6:function kC6(d){this.a=d},
kC7:function kC7(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
kAH:function kAH(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kub:function kub(d,e){this.a=d
this.b=e},
kuc:function kuc(d,e,f){this.a=d
this.b=e
this.c=f},
ktZ:function ktZ(d,e,f){this.a=d
this.b=e
this.c=f},
kud:function kud(d,e){this.a=d
this.b=e},
ktc:function ktc(d){this.a=d},
kte:function kte(){},
ktf:function ktf(d,e,f){this.a=d
this.b=e
this.c=f},
ksX:function ksX(d,e,f){this.a=d
this.b=e
this.c=f},
ktg:function ktg(d,e){this.a=d
this.b=e},
kth:function kth(d,e){this.a=d
this.b=e},
kuR:function kuR(d,e){this.a=d
this.b=e},
kA_:function kA_(d,e){this.a=d
this.b=e},
kzQ:function kzQ(d,e){this.a=d
this.b=e},
kzK:function kzK(d){this.a=d},
kzo:function kzo(d,e){this.a=d
this.b=e},
kzv:function kzv(d,e,f){this.a=d
this.b=e
this.c=f},
kyF:function kyF(d){this.a=d},
kx6:function kx6(d,e){this.a=d
this.b=e},
kwK:function kwK(d,e){this.a=d
this.b=e},
kwn:function kwn(d,e,f){this.a=d
this.b=e
this.c=f},
kvV:function kvV(d,e){this.a=d
this.b=e},
kvo:function kvo(d,e){this.a=d
this.b=e},
kvX:function kvX(d,e){this.a=d
this.b=e},
kvn:function kvn(d,e){this.a=d
this.b=e},
kvY:function kvY(d,e){this.a=d
this.b=e},
kvm:function kvm(d,e){this.a=d
this.b=e},
kvZ:function kvZ(d,e){this.a=d
this.b=e},
kvl:function kvl(d,e){this.a=d
this.b=e},
kxk:function kxk(d,e){this.a=d
this.b=e},
kwL:function kwL(d,e){this.a=d
this.b=e},
kwM:function kwM(d,e,f){this.a=d
this.b=e
this.c=f},
kwo:function kwo(d){this.a=d},
ljs:function ljs(d){this.a=d},
c9B:function c9B(d,e){this.a=d
this.b=e},
biF:function biF(d,e){this.b=d
this.a=e},
lqK:function lqK(d){this.a=d},
lqJ:function lqJ(d,e){this.a=d
this.b=e},
lqj:function lqj(d,e){this.a=d
this.b=e},
lqL:function lqL(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lqh:function lqh(d,e){this.a=d
this.b=e},
lqi:function lqi(d){this.a=d},
kPu:function kPu(d){this.a=d},
kPv:function kPv(d,e,f){this.a=d
this.b=e
this.c=f},
kPa:function kPa(d,e,f){this.a=d
this.b=e
this.c=f},
kJW:function kJW(d){this.a=d},
kJX:function kJX(d,e){this.a=d
this.b=e},
kJY:function kJY(d){this.a=d},
kJo:function kJo(d,e){this.a=d
this.b=e},
kJn:function kJn(d){this.a=d},
kLf:function kLf(d){this.a=d},
kKM:function kKM(d,e){this.a=d
this.b=e},
kKL:function kKL(d,e){this.a=d
this.b=e},
kKD:function kKD(d,e){this.a=d
this.b=e},
kLp:function kLp(d){this.a=d},
kOY:function kOY(d){this.a=d},
kOS:function kOS(d){this.a=d},
kOE:function kOE(d){this.a=d},
kOl:function kOl(){},
kNB:function kNB(d){this.a=d},
kLW:function kLW(d,e){this.a=d
this.b=e},
kNC:function kNC(d){this.a=d},
kLV:function kLV(d,e){this.a=d
this.b=e},
kNE:function kNE(d){this.a=d},
kLU:function kLU(d,e){this.a=d
this.b=e},
kNF:function kNF(d){this.a=d},
kLS:function kLS(d,e){this.a=d
this.b=e},
kNG:function kNG(d){this.a=d},
kNH:function kNH(d){this.a=d},
kLR:function kLR(d,e){this.a=d
this.b=e},
kNI:function kNI(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aNz:function aNz(d,e){this.c=d
this.a=e},
bQF:function bQF(){this.d=$
this.c=this.a=null},
igd:function igd(d){this.a=d},
ifP:function ifP(d){this.a=d},
ifq:function ifq(d,e){this.a=d
this.b=e},
ifQ:function ifQ(d){this.a=d},
ifp:function ifp(d,e){this.a=d
this.b=e},
ifR:function ifR(d){this.a=d},
ifo:function ifo(d,e){this.a=d
this.b=e},
l3K:function l3K(d){this.a=d},
l2J:function l2J(d){this.a=d},
l1R:function l1R(){},
l1S:function l1S(d){this.a=d},
l1T:function l1T(d){this.a=d},
l1U:function l1U(d,e){this.a=d
this.b=e},
l1V:function l1V(d,e){this.a=d
this.b=e},
l3a:function l3a(){},
kWo:function kWo(d){this.a=d},
kWp:function kWp(){},
kXd:function kXd(d,e){this.a=d
this.b=e},
kYe:function kYe(d){this.a=d},
kYG:function kYG(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kZf:function kZf(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kZ6:function kZ6(d){this.a=d},
kYR:function kYR(d){this.a=d},
kZ8:function kZ8(d){this.a=d},
kYK:function kYK(d){this.a=d},
kZ7:function kZ7(d){this.a=d},
kYP:function kYP(d,e,f){this.a=d
this.b=e
this.c=f},
kYQ:function kYQ(d){this.a=d},
kXQ:function kXQ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kYf:function kYf(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kYg:function kYg(d){this.a=d},
kYi:function kYi(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
l_W:function l_W(d,e){this.a=d
this.b=e},
l_Q:function l_Q(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kWM:function kWM(d,e){this.a=d
this.b=e},
kWL:function kWL(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dp3:function dp3(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
iHl:function iHl(){},
dl6:function dl6(d,e,f){this.c=d
this.d=e
this.a=f},
iAA:function iAA(d,e){this.a=d
this.b=e},
bja:function bja(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lfy:function lfy(){},
lfi:function lfi(d){this.a=d},
lex:function lex(d){this.a=d},
ley:function ley(d){this.a=d},
lez:function lez(d){this.a=d},
lfY:function lfY(d,e){this.a=d
this.b=e},
le0:function le0(d){this.a=d},
ldb:function ldb(d){this.a=d},
ldf:function ldf(d){this.a=d},
ldc:function ldc(d){this.a=d},
ldd:function ldd(d){this.a=d},
lcE:function lcE(d){this.a=d},
lgi:function lgi(d){this.a=d},
bHF:function bHF(d,e){this.c=d
this.a=e},
dVD:function dVD(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
k98:function k98(d){this.a=d},
k99:function k99(d){this.a=d},
k9a:function k9a(d){this.a=d},
k96:function k96(d){this.a=d},
k97:function k97(d){this.a=d},
k95:function k95(d,e){this.a=d
this.b=e},
k94:function k94(d){this.a=d},
k93:function k93(d){this.a=d},
lrr:function lrr(d){this.a=d},
ca5:function ca5(d,e){this.c=d
this.a=e},
apC(d,e,f,g,h){return new D.Mq(d,h,e,g,f,null)},
mlI(d,e,f,g,h,i,j){return new D.Qw(g,i,j,d,h,!0,e,null,null,f,null)}},L,D,N,A6,Ay,Az,AA,P,AB,M,E,AC,S,Z,AD,A7,AE,H,AF,A8,AG,T,A9,AH,Aa,A_,AI,AJ,AK,AL,AM,Ab,Ac,Ad,AN,O,U,Q,AO,AP,AQ,AR,AS,Ae,AT,Af,AU,Ag,AV,AW,F,I,AX,K,AY,AZ,B_,Ah,B0,B1,B2,B3,B4,Ai,B5,B6,B7,B8,B9,Ba,Bb,Bc,A0,A1,Bd,Be,Bf,R,Bg,Bh,W,X,Bi
J=c[1]
B=c[0]
C=c[2]
A2=c[761]
Aj=c[983]
Ak=c[986]
Y=c[353]
Al=c[1001]
A3=c[994]
G=c[343]
A4=c[993]
Am=c[1043]
An=c[1000]
Ao=c[991]
Ap=c[1006]
Aq=c[1007]
Ar=c[390]
As=c[340]
At=c[933]
Au=c[180]
Av=c[1008]
A5=c[438]
Aw=c[957]
V=c[342]
Ax=c[715]
A=a.updateHolder(c[39],A)
L=c[1041]
D=c[64]
N=c[731]
A6=c[1042]
Ay=c[1028]
Az=c[877]
AA=c[336]
P=c[226]
AB=c[171]
M=c[921]
E=c[233]
AC=c[229]
S=c[181]
Z=c[268]
AD=c[207]
A7=c[309]
AE=c[498]
H=c[918]
AF=c[631]
A8=c[332]
AG=c[581]
T=c[206]
A9=c[924]
AH=c[276]
Aa=c[165]
A_=c[195]
AI=c[953]
AJ=c[670]
AK=c[950]
AL=c[951]
AM=c[337]
Ab=c[952]
Ac=c[935]
Ad=c[947]
AN=c[725]
O=c[328]
U=c[325]
Q=c[354]
AO=c[949]
AP=c[927]
AQ=c[926]
AR=c[366]
AS=c[928]
Ae=c[247]
AT=c[944]
Af=c[861]
AU=c[605]
Ag=c[297]
AV=c[442]
AW=c[194]
F=c[341]
I=c[363]
AX=c[255]
K=c[346]
AY=c[223]
AZ=c[215]
B_=c[948]
Ah=c[205]
B0=c[315]
B1=c[938]
B2=c[494]
B3=c[298]
B4=c[143]
Ai=c[962]
B5=c[954]
B6=c[955]
B7=c[481]
B8=c[177]
B9=c[319]
Ba=c[453]
Bb=c[960]
Bc=c[618]
A0=c[970]
A1=c[971]
Bd=c[972]
Be=c[203]
Bf=c[148]
R=c[595]
Bg=c[163]
Bh=c[932]
W=c[313]
X=c[365]
Bi=c[981]
A.cKK.prototype={
sey(d){var x=this
if(d.i(0,x.bQ))return
x.bQ=d
x.cC=new A.biF(d,null)
x.bN()},
sfE(d){if(d===this.bK)return
this.bK=d
this.bN()},
suO(d){if(d.i(0,this.c8))return
this.c8=d
this.bN()},
aT(d){this.cC=new A.biF(this.bQ,null)
this.bnr(d)},
av(){this.cC=null
this.bns()},
m(){this.cC=null
this.ld()},
L(d,e){var x,w=this,v=w.A$
if(v==null||!v.dy.w)return
x=new A.fNK(w,d,e,w.bhf())
switch(w.bK.a){case 0:x.$0()
v=w.A$
v.toString
d.f2(v,e)
break
case 1:d.f2(v,e)
x.$0()
break}}}
A.cKX.prototype={
gmo(){var x=this.A$
if(x!=null)return x.gmo()
return F.ip.prototype.gmo.call(this)},
eR(d){if(!(d.b instanceof F.DS))d.b=new F.DS(C.O)},
bC(){var x=this,w=x.A$
w.toString
w.bn(y.cN.a(B.N.prototype.ga3.call(x)),!0)
x.dy=x.A$.dy},
L(d,e){var x=this.A$
if(x!=null)d.f2(x,e)},
Iw(d,e,f){var x=this.A$
return x!=null&&x.dy.r>0&&x.acV(d,e,f)},
iA(d,e){var x=d.b
x.toString
y.v.a(x).YZ(e)}}
A.c1J.prototype={
aT(d){var x
this.dM(d)
x=this.A$
if(x!=null)x.aT(d)},
av(){this.dN()
var x=this.A$
if(x!=null)x.av()}}
A.crn.prototype={
aK(d){var x=new A.cKK(this.e,C.R,B.Os(d,null),null,B.aS())
x.aI()
x.sbv(null)
return x},
b0(d,e){e.sey(this.e)
e.sfE(C.R)
e.suO(B.Os(d,null))}}
A.bQa.prototype={
p(){return new A.bQq()}}
A.bQq.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.b_(x.as.b.b,w)
v=this.d=new F.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
gj0(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.b_(x.as.b.c,w)
v=this.e=new F.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
m(){var x=this.geo(),w=$.a3()
x.k1$=w
x.id$=0
x=this.gj0()
x.k1$=w
x.id$=0
this.R()},
cbz(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jS(u.d).length===0)return D.apH(C.aE,Ao.ww,v,N.EO,B.d(new E.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=D.bE(u)
if(x==null)x=$.bC()
u=w.a
return new P.re(u.c.a.c,u.d,new A.i8q(x),new A.i8r(w),M.kZ,v)},
b1X(){return new AW.tz(new A.i8Y(this),new A.i8Z(this),null)},
cj(){var x=0,w=B.aq(y.H),v=this
var $async$cj=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cR(),$async$cj)
case 2:if(e&&v.c!=null)v.a.c.a.c.fv(null)
return B.ao(null,w)}})
return B.ap($async$cj,w)},
h(d){return new B.bx(new A.idI(this,d),null,this.a.c.a.c,null)}}
A.bNA.prototype={
h(d){var x,w=this,v=null,u=B.d(w.d,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.U(d,C.A)
t=t==null?v:t.gT()
t=(t==null?C.w:t).a7(1)>=1.6?B.d(w.c.h2(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.U(d,C.A)
x=x==null?v:x.gT()
x=(x==null?C.w:x).a7(1)>=1.6?v:B.d(w.c.h2(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return D.yx(!1,v,new A.hOJ(w,d),!1,v,v,t,u,v,x)}}
A.c9B.prototype={
vW(d){return new A.biF(this,null)},
i(d,e){if(e==null)return!1
return e instanceof A.c9B&&e.a.i(0,this.a)&&e.b===this.b},
ga9(d){return B.aI(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.biF.prototype={
mz(d,e,f){var x=f.e,w=e.a,v=e.b,u=this.b
return D.xj(d,new B.F(w,v,w+x.a,v+x.b),u.a,C.ae,N.jR,u.b,C.T,1)}}
A.aNz.prototype={
p(){return new A.bQF()}}
A.bQF.prototype={
gcn(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dz()
v=P.uG(x.i(0,B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aJ()
u.d=v
t=v}return t},
m(){var x=this.gcn()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bx(new A.igd(this),null,this.gcn(),null)}}
A.dp3.prototype={
h(a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=D.bE(a4)
if(a3==null)a3=$.bC()
x=a3.a
w=$.dz()
v=B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0)
u=this.d
t=C.d.aL(u,0,new A.iHl())
s=t<=0?60:C.i.a4(O.Rw(1,!0,t/60,0,0,2).d*60)
r=D.bE(a4)
r=D.it(x,(r==null?$.bC():r).d.a.d)
q=this.c
p=a3.b.r
o=B.d(q.b4(s),a2,a2,a2,a2,a2,a2,a2,a2,a2,p.u(x.dx),a2,a2,a2,a2,a2)
n=y.p
m=B.a([],n)
for(u=G.a0(u,0,y.bL),l=J.P(u.a),u=u.b,k=new G.a1(l,u),j=y.O,i=this.e;k.B();){h=k.c
h=h>=0?new B.w(u+h,l.gF()):B.M(B.X())
g=h.a
f=h.b
h=B.T(B.am(v),B.aw(v),B.aF(v)+g,0,0,0,0)
h=q.gcw()[B.b8(h)-1]
e=q.b4(f)
d=""+g
a0=B.T(B.am(v),B.aw(v),B.aF(v)+g,0,0,0,0)
a0=a0.a===w.a&&a0.b===w.b&&a0.c===w.c
if(i){a1=B.T(B.am(v),B.aw(v),B.aF(v)+g,0,0,0,0)
a1=(q.a===H.ao?H.cq[B.b8(a1)-1]:q.gcw()[B.b8(a1)-1])[0]}else{a1=B.T(B.am(v),B.aw(v),B.aF(v)+g,0,0,0,0)
a1=q.a===H.ao?H.cq[B.b8(a1)-1]:q.gcw()[B.b8(a1)-1]}d=B.i(B.a([new F.bv(1,C.a9,new A.dl6(f/s,a0,new G.ax("today-day-slot-"+d,j)),a2),new B.O(a1,a2,p,a2,a2,a2,a2,a2,a2,a2,1,a2,a2,a2,a2,a2,new G.ax("today-day-label-"+d,j))],n),C.h,a2,C.b,C.j,4,C.c)
m.push(new F.bv(1,C.a9,new B.dg(new B.hj(a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,h+", "+e,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2,a2,a2,a2),!1,!1,a2,!0,!1,d,a2),a2))}return new D.fr(r,new B.n(A2.o6,B.i(B.a([o,F.Q(new B.ac(new B.aj(a2,a2,new B.c6(new B.al(x.x,1,C.K,-1),C.p,C.p,C.p),a2,a2,a2,a2,C.V),C.R,F.C(m,C.k,a2,C.b,C.j,0,a2,a2),A0.zU),1)],n),C.k,a2,C.b,C.j,3,C.c),a2),M.j3)}}
A.dl6.prototype={
h(d){var x=D.bE(d)
return new G.a6(new A.iAA(this,(x==null?$.bC():x).a),null)}}
A.bja.prototype={
gfL(){var x=this.d
return x===$?this.d=AB.B1(new A.lfy()):x},
m(){var x=this.e
x.k1$=$.a3()
x.id$=0
this.R()},
cR(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cR=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.gi8())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(D.mcy(new A.lfi(r),p,y.y),$async$cR)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jI()
v=p
s=[1]
x=4
break
s.push(5)
x=4
break
case 3:s=[2]
case 4:u=2
r.r=!1
x=s.pop()
break
case 5:case 1:return B.ao(v,w)
case 2:return B.an(t.at(-1),w)}})
return B.ap($async$cR,w)},
bJ(d){return this.bhQ(d)},
bhQ(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bJ=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cR(),$async$bJ)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fv(null)
x=6
return B.ae($.aE.gpH(),$async$bJ)
case 6:case 5:if(u.c!=null)u.a.c.fm(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bJ,w)},
dE(d){return this.czt(d)},
czt(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dE=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cR(),$async$dE)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fv(d)
return B.ao(null,w)}})
return B.ap($async$dE,w)},
hC(){var x,w=this,v=null,u=w.a.c
if(u.f){u=u.as
u=(u==null?v:u.gi8())===!0&&w.a.c.jI()}else u=!1
if(u){AD.xl()
u=w.gfL()
x=w.c
x.toString
u=$.aE.CW$.x.v(0,u.c)
if(u==null)u=x
D.mcC(u,B.d(new E.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v,v)}},
eK(){var x=0,w=B.aq(y.H),v=this,u
var $async$eK=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bJ(H.bm),$async$eK)
case 2:if(v.c!=null&&v.a.c.r===H.bm){u=v.a.c
u.fm(H.bm)
u.CW=0
u.X()}return B.ao(null,w)}})
return B.ap($async$eK,w)},
ig(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new E.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.M)
for(v=0;v<4;++v){u=H.bN[v]
t=new E.e(q.a.c.b.b)
s=u.a
w.push(new D.apv(new B.O([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new A.lfY(q,u),new B.bZ(A3.qT[s],p,p,p,p,p,p,p,p,p,p,p,p,p),p))}t=B.d(new E.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cxG(B.b2(R.fm,p,p,p,p,p,p,p,p,p,p,p,p,p),t,A.mYq(q),p))
t=B.d(new E.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cxG(B.b2(AO.o8,p,p,p,p,p,p,p,p,p,p,p,p,p),t,q.giz(),p))
t=q.a.c
if(t.as!=null){t=B.d(new E.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=q.c
s.toString
r=S.eP()
w.push(D.cxG(p,t,q.giq(),Z.iG(s,new B.cI(C.cZ,!S.eP(),!1,!1,r,C.aO),!0)))}D.nbI(x,w,o)},
gj2(){var x,w=new E.e(this.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=S.eP()
return D.F7(L.dsQ,null,this.glm(),null,w+"  "+Z.iG(v,new B.cI(C.fd,!S.eP(),!1,!1,x,C.aO),!0))},
kA(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new E.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new E.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=D.apH(B.a([D.kc(B.d(O.S(v).gi4(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.gea())],y.p),t,x,N.a6U,w)
s=w
break
case 0:s=new E.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(L.e88)
s=B.J(t,t,t,D.F9(x,t,t,t),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bx(new A.le0(this),null,this.a.c,null)},
aDH(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.kx(7,g)
for(x=0;x<7;++x)f[x]=B.T(B.am(d),B.aw(d),B.aF(d)+x,0,0,0,0)
w=m.a.c.hD(d)
v=y.s
u=B.a([],v)
for(t=0;t<7;++t){s=f[t]
r=m.a.c.b.b
u.push(r===H.ao?H.cq[B.b8(s)-1]:new E.e(r).gcw()[B.b8(s)-1])}r=new E.e(m.a.c.b.b).j(k,j,i,h)
q=B.a([],y.cw)
for(t=0;t<7;++t)q.push(w[t]/60)
p=m.c
p.toString
p=D.bE(p)
o=B.a([new D.C2(r,q,(p==null?$.bC():p).a.cy)],y.F)
v=B.a([],v)
for(g=G.a0(f,0,g),r=J.P(g.a),g=g.b,q=new G.a1(r,g);q.B();){p=q.c
p=p>=0?new B.w(g+p,r.gF()):B.M(B.X())
n=m.a.c.b.b
v.push(new E.e(n).gcw()[B.b8(p.b)-1]+" "+new E.e(n).b4(w[p.a]))}g=m.c
g.toString
g=B.U(g,C.A)
g=g==null?l:g.gT()
g=C.i.H((g==null?C.w:g).a7(12)/12,1,1.6)
r=m.a.c.b.b
q=new E.e(r).j(k,j,i,h)
r=C.d.aF(v,new E.e(r).j(", ","\u060c ","\u3001",", "))
return B.J(l,l,l,new B.a2(!0,D.mIf(155*g,u,new E.e(m.a.c.b.b).j(k,j,i,h),o,new As.qw("","",l,new A.lgi(m))),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,q,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,r)}}
A.bHF.prototype={
p(){return new A.dVD(new B.ak(null,y.bq))}}
A.dVD.prototype={
gfZ(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pd()
w=P.v6(x,v.a.c,$.nh6())
w.dt()
v.d!==$&&B.aJ()
v.d=w
u=w}return u},
m(){this.gfZ().m()
this.R()},
h(d){return new B.bx(new A.k98(this),null,this.gfZ().b,null)}}
A.ca5.prototype={
p(){var x=null,w=y.z
return new A.bja(new F.cB(I.bt,$.a3()),new B.ak(x,y.r),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
var z=a.updateTypes(["~(ki)","z(h7)","WG(c)","a6()","ev(c,E)","fg(c)","~()","bI<~>()","apG()","kz<l>(c,E)","WJ<~>(b(c))","Mq(c)","apA(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dV?,l,+(l,l,l,l)),z,ji))","Ko(c)","~(ep)","BS(c,E)","ba(c,cB,~()?)","a1R(c,~(),z)","Ms(c)","~(eo)","~(en)","hz(c,E)","hz(c)","ky<a8?>(c,b?)","a6(c,b?)","aNz(c)","~(eR)","~(ek)","hr(c,b?)","Ms(c,iI<aX>)","b(Ms)","ub(c,k4)","~(bY)","apL(c,e1)","Df(c,bY,W<V>)","C1(c,W<V>,b?)","l(r,fz)","a1V(b)","b(c,dW,hH)","b(c,hE)","l(r,l,fz)","apt(c,b?)","AM(dE)","~(F8)"])
A.fNK.prototype={
$0(){var x,w,v,u=this,t=u.a,s=t.cC
s.toString
x=u.d
w=x.a
v=x.b
return s.mz(u.b.ger(),u.c.au(0,new B.q(w,v)),t.c8.Lu(new B.A(x.c-w,x.d-v)))},
$S:0}
A.i8q.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.e,C.a1,x,x,x,x)},
$S:61}
A.i8r.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.b_(t[5],u)
x=t[2]
w=x==="maya"?K.cC:K.fp
x=v.d6(x)
v=t[0]
return D.nr7(null,e.c,x,w,t[3],u,v)},
$S:z+12}
A.i8Y.prototype={
$1(d){var x=this.a.a
return x.c.a.c.ms(x.d,d)},
$S:1}
A.i8Z.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.Q(D.bwy(e,!0,x,x,x,x,x,x,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,x,x,x,!1,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x),1),D.F7(Aw.pK,x,f,x,new E.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.ct,x,C.b,C.j,8,x,x)},
$S:z+16}
A.idI.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.id7(x,v,this.b),null,v,null)},
$S:11}
A.id7.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jS(a6.b.a),a8=a5.a.c.a.c.x===H.h8,a9=B.a4(this.c,C.af,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.jB(new E.e(a5.a.c.a.c.b.b)):C.dI,b2=a5.a,b3=b2.c,b4=D.aYy(C.aE,a5.gik(),B.d(new E.e(b3.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h))
if(a8){b3=a9?h:a5.b1X()
x=b3
b3=b2
b2=x}else{b2=b3.c
b2.toString
b3=S.eP()
b3=Z.iG(b2,new B.cI(C.cZ,!S.eP(),!1,!1,b3,C.aO),!0)
b2=a6.gi8()?a5.a.c.giq():h
w=a5.a
b3=D.mlM(D.Mk(!1,B.d(new E.e(w.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),L.dsn,h,b2),b3)
b2=b3
b3=w}b3=b3.c.a.c
w=b3.x
b3=b3.b.b
v=y.p
b3=B.a([D.mlK(new A.icN(a5),w.a,B.a([B.d(new E.e(b3).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new E.e(b3).q8(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.cbz()],v)
if(a9)a6.push(a5.b1X())
C.d.D(b3,a6)}else{w=D.f6M(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,N.JL)
u=new E.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=D.bwy(a5.geo(),!0,h,b1.v(0,"title"),h,h,h,h,h,h,h,u,1,h,new A.icO(a5,a6),h,h,!1,h,h,h)
t=new E.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=D.mlL(a5.gj0(),h,h,t,7,3,new A.icP(a5,a6))
s=new E.e(a5.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.T(2020,1,1,0,0,0,0)
q=B.T(2040,12,31,0,0,0,0)
q=D.mIk($.dz(),b1.v(0,"due"),r,s,q,a6.grr(),b0.f)
s=D.apy(new E.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),!0)
r=C.q.H(b0.r,5,480)
p=a5.a.c.a.c.b.b
r=B.a([s,new B.a7(C.F,h,h,D.mIu(new E.e(p).ga0O(),480,5,new A.icQ(a6,b0),new E.e(p).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),5,r),h)],v)
o=b1.v(0,"estimate")
if(o!=null)r.push(D.bvO(h,o,h,h))
s=B.i(r,C.k,h,C.b,C.j,4,C.c)
r=a5.a.c.a.c.b.b
p=D.apy(new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1),!0)
r=new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.P)
for(m=y.C,l=0;l<3;++l){k=M.jn[l]
j=new E.e(a5.a.c.a.c.b.b)
n.push(new D.Dh(k,new B.O([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=B.i(B.a([p,D.mlH(!0,new A.icR(a6,b0),n,b0.w,r,y.W)],v),C.k,h,C.b,C.j,6,C.c)
p=D.apy(new E.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),!0)
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=H.i_[l]
j=new E.e(a5.a.c.a.c.b.b)
n.push(new D.a1L(new B.O([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.icS(a6,i),h))}p=B.i(B.a([p,Ag.i2(n,I.au,8,8)],v),C.v,h,C.b,C.j,6,C.c)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([D.yx(!1,h,h,!1,h,h,h,B.d(new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),D.mIg(new A.icT(a6,b0),new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),D.yx(!1,h,h,!1,h,h,h,B.d(new E.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),D.mIw(new A.icU(a6,b0),new E.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.bNA(new E.e(m),new E.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new A.i9Q(a6),h))}C.d.D(b3,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a6(new A.i9R(a5,b0,b1,a6),h),q,s,r,p,D.F9(n,0,h,h)],v))}return F.q4(!1,A.apC(B.i(b3,C.k,h,C.b,C.j,18,C.c),b2,!1,!0,b4),new A.i9S(a5),y.X)},
$S:z+23}
A.i9S.prototype={
$2(d,e){if(!d)this.a.cj()},
$S:83}
A.icN.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=Bb.lX[d]
x.X()
return null},
$S:2}
A.icO.prototype={
$1(d){return this.b.pq(d,this.a.a.c.a.c.b.b)},
$S:1}
A.icP.prototype={
$1(d){return this.b.pm(d,this.a.a.c.a.c.b.b)},
$S:1}
A.i9R.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=B.a4(d,C.af,y.w).w,k=e.b
if(k>=600){x=B.U(d,C.A)
x=x==null?m:x.gT()
w=(x==null?C.w:x).a7(1)<1.5}else w=!1
if(!(l.a.a<600))k=w?(k-16)/2:C.i.H(k,0,320)
l=n.a
x=new E.e(l.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=n.b
u=y.s
t=B.a([],u)
for(s=0;s<3;++s)t.push(H.bn[s].a)
r=n.c
q=n.d
p=y.N
t=D.mlD(l.a.c.a.c.gl3(),r.v(0,"project"),m,x,new A.i9s(q,v),t,!0,v.d,p)
x=l.a.c.a.c.b.b
o=new E.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=new E.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(H.bX[s].a)
return F.bg(I.L,B.a([new B.u(k,m,t,m),new B.u(k,m,D.mlD(l.a.c.a.c.gl2(),r.v(0,"assignee"),x,o,new A.i9t(q,v),u,!0,v.e,p),m)],y.p),I.au,C.x,I.L,16,16,m)},
$S:z+4}
A.i9s.prototype={
$1(d){var x=this.a
x.b=this.b.p7(d)
x.X()
return null},
$S:1}
A.i9t.prototype={
$1(d){var x=this.a
x.b=this.b.p0(d)
x.X()
return null},
$S:1}
A.icQ.prototype={
$1(d){var x=this.a
x.b=this.b.p5(d)
x.X()
return null},
$S:2}
A.icR.prototype={
$1(d){var x=this.a
x.b=this.b.p6(d)
x.X()
return null},
$S:z+14}
A.icS.prototype={
$1(d){return this.a.o2(this.b)},
$S:3}
A.icT.prototype={
$1(d){var x=this.a
x.b=this.b.nR(d===!0)
x.X()
return null},
$S:26}
A.icU.prototype={
$1(d){var x=this.a
x.b=this.b.ob(d)
x.X()
return null},
$S:3}
A.i9Q.prototype={
$1(d){var x=this.a
x.b=x.b.p8(d)
x.X()
return null},
$S:2}
A.hOJ.prototype={
$0(){return this.bgL()},
bgL(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new D.F8(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(D.ed9(new A.hOm(t,s),r,null,B.d(s.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),y.D),$async$$0)
case 2:u=e
if(u!=null&&r.e!=null)s.f.$1(u.a*60+u.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.hOm.prototype={
$1(d){return new Ae.fg(new A.hOe(this.a,this.b),null)},
$S:z+5}
A.hOe.prototype={
$2(d,e){var x=null,w=this.a,v=this.b
return B.i(B.a([D.mIA(1,new A.hNZ(w,e),v.d,w.a),D.Mk(!1,B.d(v.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.hO_(w,d))],y.p),C.h,x,C.b,C.f,16,C.c)},
$S:128}
A.hNZ.prototype={
$1(d){return this.b.$1(new A.hNY(this.a,d))},
$S:z+43}
A.hNY.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.hO_.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x)
return null},
$S:0}
A.jEZ.prototype={
$1(d){return new E.e(this.a.a.c.b.b).b4(C.i.a4(d))},
$S:4}
A.kEF.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iN()},
$S:95}
A.kEE.prototype={
$1(d){return A.mtS(new A.kEv(this.a))},
$S:93}
A.kEv.prototype={
$1(d){var x=this.a
return new B.bx(new A.kEi(x),null,x.a.c,null)},
$S:136}
A.kEi.prototype={
$2(d,e){return new G.a6(new A.kE5(this.a),null)},
$S:z+24}
A.kE5.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return T.wK(new A.kDk(w,x),new A.kDm(),new A.kDn(w),new A.kDo(w,x),462,new A.kDp(w),v,null,y.N)},
$S:z+9}
A.kDp.prototype={
$1(d){if(d==null)this.a.a.c.fv(null)},
$S:63}
A.kDo.prototype={
$1(d){var x=this.a
return x.gfL().tz(A.nG8(x),this.b)},
$S:7}
A.kDm.prototype={
$1(d){return D.mlF(d,null,y.H)},
$S:z+10}
A.kDk.prototype={
$2(d,e){var x=this.a
return x.gfL().tm(new G.a6(new A.kCS(e,x),null),this.b)},
$S:92}
A.kCS.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bQa(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.kDn.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=D.aYy(C.aE,w,B.d(new E.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===M.ex&&u.gjD().length!==0
v=v.a.c.b.b
x=B.d(new E.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.apC(A.nM_(AX.pM(D.apH(C.aE,Bi.JY,B.d(new E.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),N.EO,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.kyW.prototype={
$0(){return A.mXV(this.a)},
$S:0}
A.kAc.prototype={
$1(d){return d.lp()},
$S:z+0}
A.kC1.prototype={
$1(d){var x=this.a.a.c
new A.kAN(d).$1(x.c)
x.X()
return null},
$S:1}
A.kAN.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.kC2.prototype={
$1(d){var x,w=null,v=this.a,u=A.nFG(v),t=this.b,s=t.gj8(),r=v.a
if(s===0)t=new E.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new E.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(s).dI(t.gj8())+")"}u=D.kc(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),L.dsd,!1,w,u)
t=v.a.c
s=t.e
t=t.b.b
x=[u,D.kc(B.d(s?new E.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,!1,w,new A.kAM(v))]
return Aa.up(C.d.gai(x),w,w,6,C.d.gb8(x),8)},
$S:z+13}
A.kAM.prototype={
$0(){return this.a.a.c.pt()},
$S:0}
A.kC3.prototype={
$1(d){var x=this.a.a.c
new A.kAK().$1(x.c)
x.X()
return null},
$S:3}
A.kAK.prototype={
$1(d){return d.a=M.fu},
$S:z+0}
A.kC4.prototype={
$1(d){var x=this.a.a.c
new A.kAJ(this.b).$1(x.c)
x.X()
return null},
$S:3}
A.kAJ.prototype={
$1(d){return d.d=d.d.e3(B.ct([this.a],y.X))},
$S:z+0}
A.kC5.prototype={
$1(d){var x=this.a.a.c
new A.kAI(this.b).$1(x.c)
x.X()
return null},
$S:3}
A.kAI.prototype={
$1(d){return d.e=d.e.e3(B.ct([this.a],y.X))},
$S:z+0}
A.kC6.prototype={
$0(){return this.a},
$S:z+8}
A.kC7.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=(e.b-1080)/2,n=q.a
if(o>n)n=o
x=q.b
w=x.c
w.toString
w=B8.Ke(w)
v=B.aM(q.d,y.l)
u=q.e
t=u.length
if(t===0)v.push(q.f)
else v.push(D.aYr(B.d(new E.e(x.a.c.b.b).oP(t),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)))
v=B.i(v,C.k,p,C.b,C.j,12,C.c)
t=q.r
s=x.c
s.toString
s=B.U(s,C.iz)
s=s==null?p:s.as
r=y.p
return B3.tC(0,p,C.n,p,C.u,p,I.h6,p,p,p,!1,p,C.y,!1,B.a([new F.DQ(new B.K(n,24,n,32+w+q.c.r.d),new B4.S5(B.a([new Be.ob(v,p),new A.crn(new A.c9B(t,s===!0),Bf.NC(new A.kAH(u,q.w,t,x),u.length,p),p)],r),p),p)],r))},
$S:z+15}
A.kAH.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a,r=s[e],q=e===0?u.b:C.as
q=AC.BK(e===s.length-1?u.b:C.as,q)
x=u.c.d
w=B.dp(t,t,x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,!0,t,t,t,t,t,t,t,t)
v=B.a([],y.p)
if(e>0)v.push(L.crr)
v.push(A.nF7(u.d,s[e]))
return new B.h2(q,t,C.at,B.bB(F.bG(B.i(v,C.k,t,C.b,C.f,0,C.c),t,t,t,t,w,t,t,t),new B.bf(t,t,t,t,t,x,t,t,t)),new G.ax("task-well-row-"+r.a,y.O))},
$S:1219}
A.kub.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mR(v.a):x.dE(v)},
$S:0}
A.kuc.prototype={
$0(){var x=this.a,w=this.b
return A.bhA(x,w,new A.ktZ(x,w,this.c))},
$S:0}
A.ktZ.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.kud.prototype={
$0(){return A.mXL(this.a,this.b)},
$S:0}
A.ktc.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.kte.prototype={
$1(d){return d.y},
$S:z+1}
A.ktf.prototype={
$0(){var x=this.a,w=this.b
return A.bhA(x,w,new A.ksX(x,w,this.c))},
$S:0}
A.ksX.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.ktg.prototype={
$0(){return A.e_J(this.a,this.b)},
$S:0}
A.kth.prototype={
$0(){return A.mXL(this.a,this.b)},
$S:0}
A.kuR.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.F7(L.ds5,null,e,null,w+(x===H.ao?"\u060c ":" \xb7 ")+this.b)},
$S:z+17}
A.kA_.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pf(this.b),u=w.gfL(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
D.mcC(u,B.d(new E.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new E.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kzQ(w,v))},
$S:0}
A.kzQ.prototype={
$0(){var x=this.a.a.c,w=x.a
w.po(this.b)
x.z=w.giV()
x.X()
return null},
$S:0}
A.kzK.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bn[w]
t.push(new D.C1(new B.O(E.b_(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,u,u,new A.kzo(d,v),!1,u,!1,u,u))}return D.F9(t,u,u,u)},
$S:z+18}
A.kzo.prototype={
$0(){B.aD(this.a,!1).aU(this.b.a)
return null},
$S:0}
A.kzv.prototype={
$0(){return this.a.a.c.oY(this.b,this.c)},
$S:0}
A.kyF.prototype={
$0(){return A.kv9(this.a)},
$S:8}
A.kx6.prototype={
$1(d){return new Ae.fg(new A.kwK(this.a,this.b),null)},
$S:z+5}
A.kwK.prototype={
$2(d,e){return B.i(B.a([new G.a6(new A.kwn(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.j,12,C.c)},
$S:128}
A.kwn.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a4(d,C.af,y.w).w.a.a>=600){x=B.U(d,C.A)
x=x==null?j:x.gT()
w=e.b/(x==null?C.w:x).a7(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new E.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.j)
for(q=y._,p=0;p<3;++p){o=M.jg[p]
n=new E.e(x.a.c.b.b)
r.push(new D.qW(o,new B.O([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=D.aYt(r,u,new A.kvV(t,q),s,y.A)
u=new E.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Y)
for(m=y.f,p=0;p<3;++p){o=M.jk[p]
l=new E.e(x.a.c.b.b)
n.push(new D.qW(o,new B.O([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=D.aYt(n,u,new A.kvX(t,q),r,y.B)
r=new E.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bn[p].a)
l=x.a.c
k=y.N
m=D.mlC(j,j,l.gl3(),r,new A.kvY(t,q),m,j,t.c,k)
l=new E.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bX[p].a)
return F.bg(I.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,D.mlC(j,j,x.a.c.gl2(),l,new A.kvZ(t,q),n,j,t.d,k),j)],y.p),I.au,C.x,I.L,16,24,j)},
$S:z+4}
A.kvV.prototype={
$1(d){return this.b.$1(new A.kvo(this.a,d))},
$S:z+19}
A.kvo.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kvX.prototype={
$1(d){return this.b.$1(new A.kvn(this.a,d))},
$S:z+20}
A.kvn.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kvY.prototype={
$1(d){return this.b.$1(new A.kvm(this.a,d))},
$S:19}
A.kvm.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kvZ.prototype={
$1(d){return this.b.$1(new A.kvl(this.a,d))},
$S:19}
A.kvl.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kxk.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.KN(new E.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.kwL(x,d)),new B.KN(new E.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.kwM(this.a,x,d))],y.L)},
$S:438}
A.kwL.prototype={
$0(){A.mXV(this.a)
this.b.$0()},
$S:0}
A.kwM.prototype={
$0(){var x=this.b.a.c
new A.kwo(this.a).$1(x.c)
x.X()
this.c.$0()},
$S:0}
A.kwo.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.ljs.prototype={
$2(d,e){var x=null
return F.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.R(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+21}
A.lqK.prototype={
$1(d){var x=null
return F.a5(this.a.$1(d),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+22}
A.lqJ.prototype={
$1(d){var x,w,v,u=null,t=this.a.$1(new A.lqj(d,this.b)),s=B.a([],y.p),r=J.cM(t)
if(r.gfa(t)){x=r.gb8(t).b
s.push(D.Mk(!1,B.d(r.gb8(t).a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,x))}for(r=r.gBr(t),r=B.ft(r,1,u,r.$ti.l("cE.E")),x=r.$ti,r=new B.dm(r,r.gag(0),x.l("dm<cE.E>")),x=x.l("cE.E");r.B();){w=r.d
if(w==null)w=x.a(w)
v=w.b
s.push(new D.F5(new B.O(w.a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),v,u,!1,u,!1,N.a6S,u))}return B.i(s,C.k,u,C.b,C.f,8,C.c)},
$S:199}
A.lqj.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lqL.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.lqh(d,r.e))
if(o==null)o=Al.Vj
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=F.a5(r.c.$1(d),C.n,q,C.u,q,q,q,q,q,q,!1,C.y)
w=B.a([],y.K)
for(v=J.j4(o),u=v.gBr(o),u=B.ft(u,1,q,u.$ti.l("cE.E")),t=u.$ti,u=new B.dm(u,u.gag(0),t.l("dm<cE.E>")),t=t.l("cE.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.De(new B.O(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.De(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.lqi(d),!1,!1))
if(v.gfa(o))w.push(new D.De(B.d(v.gb8(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb8(o).b,!0,!1))
return D.cxK(w,x,p)},
$S:z+2}
A.lqh.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lqi.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kPu.prototype={
$1(d){var x=this.a.a.c
x.w=A9.eS[d]
x.X()
return null},
$S:2}
A.kPv.prototype={
$0(){return new G.a6(new A.kPa(this.a,this.b,this.c),null)},
$S:z+3}
A.kPa.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.C(B.a([F.Q(j,1),new B.u(280,o,A.mYh(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.mYh(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=D.bE(n)
x=(n==null?$.bC():n).b
n=i.a.c
w=n.jc(n.Q)
n=i.a.c
v=n.b.e
u=AZ.vT(n)
n=i.c
n.toString
n=B.U(n,C.A)
n=n==null?o:n.gT()
t=(n==null?C.w:n).a7(1)
n=i.a.c.b.b
j=new E.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new E.e(n).gnq()
r=D.mIn(o,j,o,u.b,o,new E.e(n).pO(w,v),160*C.i.H(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.i(B.a([B.d(new E.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),o,o,o,o,o,o,o,o,o,x.e,o,o,o,o,o),B.d(new E.e(s).b4(v),o,o,o,o,o,o,o,o,o,x.c,o,o,o,o,o),B.d(new E.e(i.a.c.b.b).ps(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.R(r,o,o),q],l))
else s.push(F.C(B.a([r,F.Q(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(i.aDH(i.a.c.Q))
n=A.mYq(i)
s.push(D.Mk(!1,B.d(new E.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),Ad.azc,o,n))
s=D.cxE(B.i(s,C.k,o,C.b,C.j,12,C.c),o,Az.rH,o)
i=A.nGH(i,m)
n=m?F.C(B.a([F.Q(s,2),F.Q(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.i(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.nD8(i)
if(n==null){n=B.a([new A_.id(A.mWF(i),150,8,o),A.mWk(i)],l)
if(p!=null)n.push(p)
n.push(A.mVN(i,220))}else{j=B.aM(A.mWF(i),y.l)
if(p!=null)j.push(p)
n=B.a([new A_.id(j,150,8,o),new A_.id(B.a([A.mWk(i),A.mVN(i,Math.max(220,n*7/12-45))],l),300,24,o)],l)}n=B.i(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.i(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.kJW.prototype={
$0(){return this.a.a.c.k9(-1)},
$S:0}
A.kJX.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=D.bE(p)
x=(p==null?$.bC():p).b.e
p=this.b
w=B.b9(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.U(d,C.A)
u=u==null?r:u.gT()
t=Ah.jU(r,w,v,u==null?C.w:u)
q=q.a.c
s=new E.e(q.b.b).pw(q.Q,!0)
return B.d(t<=e.b?p:C.z.k7(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:99}
A.kJY.prototype={
$0(){return this.a.a.c.k9(1)},
$S:0}
A.kJo.prototype={
$1(d){var x=this.a.a.c
x.cx.a1(0,this.b,d)
x.X()
return null},
$S:118}
A.kJn.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:88}
A.kLf.prototype={
$0(){return A.kKs(this.a)},
$S:8}
A.kKM.prototype={
$1(d){return new A.aNz(this.a.a.c,this.b)},
$S:z+25}
A.kKL.prototype={
$1(d){return B.a([new B.KN(new E.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.kKD(this.b,d))],y.L)},
$S:439}
A.kKD.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.oW(x.gcn())
if(x===!0)this.b.$1(!0)},
$S:0}
A.kLp.prototype={
$0(){return A.kOx(this.a)},
$S:8}
A.kOY.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.cxK(B.a([new D.De(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kOS(d),!1,!1),new D.De(B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kOE(d),!0,!0)],y.K),x,v)},
$S:z+2}
A.kOS.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.kOE.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.kOl.prototype={
$1(d){return new B.n(AJ.eI,d,null)},
$S:24}
A.kNB.prototype={
$1(d){var x=this.a
new A.kLW(x,d).$0()
x.X()
return null},
$S:z+26}
A.kLW.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kNC.prototype={
$1(d){var x=this.a
new A.kLV(x,d).$0()
x.X()
return null},
$S:9}
A.kLV.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.kNE.prototype={
$1(d){var x=this.a
new A.kLU(x,d).$0()
x.X()
return null},
$S:z+27}
A.kLU.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kNF.prototype={
$1(d){var x=this.a
new A.kLS(x,d).$0()
x.X()
return null},
$S:3}
A.kLS.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kNG.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).b4(C.i.a4(d*60))},
$S:z+36}
A.kNH.prototype={
$1(d){var x=this.a
new A.kLR(x,d).$0()
x.X()
return null},
$S:9}
A.kLR.prototype={
$0(){return this.a.e=C.i.a4(this.b*60)},
$S:0}
A.kNI.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?F.C(B.a([F.Q(B.i(B.a([v,u,t],s),C.k,w,C.b,C.j,18,C.c),2),F.Q(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.i(B.a([v,r,u,t],s),C.k,w,C.b,C.j,18,C.c)},
$S:44}
A.igd.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new E.e(s),q=t.gcn(),p=q.f?q.jB(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:E.rk(q.a,q.b),m=B.T(2020,1,1,0,0,0,0),l=B.T(2040,12,31,0,0,0,0),k=y.p
k=B.a([D.mIl($.dz(),p.v(0,"start"),m,u,o,l,q.gq1(),n),D.F9(B.a([new A.bNA(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.ifP(t),u)],k),0,u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(D.bvO(u,x,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.g)
for(m=y.o,w=0;w<3;++w){v=H.bn[w]
n.push(new D.qW(v.a,new B.O(E.b_(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(D.aYt(n,o,new A.ifQ(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(D.mlL(u,p.v(0,"note"),q,s,5,2,new A.ifR(t)))
return B.i(k,C.k,u,C.b,C.j,12,C.c)},
$S:85}
A.ifP.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifq(x,d).$0()
w.X()
return null},
$S:2}
A.ifq.prototype={
$0(){return this.a.gcn().c=this.b},
$S:0}
A.ifQ.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifp(x,d).$0()
w.X()
return null},
$S:1}
A.ifp.prototype={
$0(){return this.a.gcn().d=this.b},
$S:0}
A.ifR.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifo(x,d).$0()
w.X()
return null},
$S:1}
A.ifo.prototype={
$0(){return this.a.gcn().e=this.b},
$S:0}
A.l3K.prototype={
$0(){return new G.a6(new A.l2J(this.a),null)},
$S:z+3}
A.l2J.prototype={
$2(b8,b9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=null,b6=b9.b,b7=B.U(b8,C.A)
b7=b7==null?b5:b7.gT()
x=b6>=590*(b7==null?C.w:b7).a7(1)
b7=B.U(b8,C.A)
b7=b7==null?b5:b7.gT()
w=32*C.i.H((b7==null?C.w:b7).a7(1),1,1.25)
b7=B.U(b8,C.A)
b7=b7==null?b5:b7.gT()
v=(b7==null?C.w:b7).a7(1)
if(x)b6=(b6-24)/2
if(v>=1.5||b6/v<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c\xa0":"\xa0\xb7\xa0"
b7=this.a
t=b7.a.c.go1()
s=new E.e(b7.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(D.yx(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.nIO(b7,t[o]))
p=b7.a.c.b.b
m=B.d(new E.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5)
p=n===0?b5:new E.e(p).oo(new B.aV(t,new A.l1R(),B.aO(t).l("aV<1>")).gag(0),t.length)
p=p==null?b5:B.d(p,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5)
q.push(D.yx(!1,AQ.RU,new A.l1S(b7),!1,b5,b5,p,m,b5,b5))
l=D.F9(q,52,s,AP.jD)
k=b7.a.c.goq()
s=new E.e(b7.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(k.length===0)q.push(D.yx(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=G.a0(k,0,y.a5),n=J.P(p.a),p=p.b,m=new G.a1(n,p),j=y.w,i=y.O,h=y.bw;m.B();){g=m.c
g=g>=0?new B.w(p+g,n.gF()):B.M(B.X())
f=g.a
e=g.b
g=k.length
d=b7.c.q(h)
d=d==null?b5:d.w.c
a0=(d==null?$.bC():d).a
d=f>0?a0.x:C.D
g=f+1<g?a0.x:C.D
g=B.i(B.a([new F.bv(1,C.a9,new B.az(d,!0,C.bB,b5),b5),new F.bv(1,C.a9,new B.az(g,!0,C.bB,b5),b5)],r),C.h,b5,C.b,C.j,0,C.c)
d=D.nQ(a0,b5).aba(0.12,0)
a1=b7.a.c.b.b
a2=e.a
a3=E.b_(a2[3],a1)
a1=new E.e(a1).o0(e)
a4=b7.c
a4.toString
a4=B.a4(a4,C.A,j)
a4=a4==null?b5:a4.w
a4=a4==null?b5:a4.gT()
if((a4==null?C.w:a4).a7(1)>=1.5)a4="\n"
else a4=b7.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new B.ad(C.N,b5,C.a0,C.n,B.a([new B.de(27,0,b5,0,2,b5,g,b5),new D.C1(new B.O(a3,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.O(a1+a4+b7.a.c.ci(a2[4]),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.u(13,13,new D.fr(d,b5,b5),new G.ax("today-blocks-lead-"+f,i)),b5,b5,b5,!1,b5,!1,b5,b5)],r),b5))}q.push(D.yx(!1,L.dtk,new A.l1T(b7),!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
a5=D.F9(q,52,s,A1.oy)
a6=b7.a.c.gn6()
s=new E.e(b7.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a6.length===0)q.push(D.yx(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=a6.length,o=0;o<a6.length;a6.length===p||(0,B.H)(a6),++o){a7=a6[o]
n=b7.a.c.b.b
m=E.b_(a7.b,n)
n=new E.e(n).gcw()[B.b8(a7.f)-1]
g=b7.c
g.toString
g=B.a4(g,C.A,j)
g=g==null?b5:g.w
g=g==null?b5:g.gT()
if((g==null?C.w:g).a7(1)>=1.5)g="\n"
else g=b7.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new D.C1(new B.O(m,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.O(n+g+b7.a.c.ci(a7.d),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.bZ(AS.pI,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,new G.ax("today-later-lead-"+a7.a,i)),b5,b5,new A.l1U(b7,a7),!1,b5,!1,b5,b5))}a8=D.F9(q,52,s,A1.oz)
s=new E.e(b7.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(p=y.x,o=0;o<5;++o){a9=H.bX[o]
n=a9.a
m=a9.b
j=E.b_(m,b7.a.c.b.b)
g=b7.c.q(h)
g=g==null?b5:g.w.c
g=W.ed(b5,b5,b5,b5,b5,b5,b5,b5,new B.aK((g==null?$.bC():g).a.db,p),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,X.aP,b5,b5)
d=b7.a.c
m=E.b_(m,d.b.b)
b0=d.jA(n)
A:{if(b0!=null){d=b7.a.c.b.b
d=E.b_(b0.b,d)
break A}d=new E.e(b7.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new D.C1(new B.O(m,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.O(d,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.a2(!0,new B.u(24,24,new B9.Fu(C.J,w,w,w,w,Ba.f0,new D.Dd(j,b5,w,g,new G.ax("today-team-lead-"+n,i)),b5),b5),b5),b5,b5,b5,!1,b5,!1,b5,b5))}b1=D.F9(q,52,s,A1.nY)
s=b7.a.c.jG(H.ja)
b2=P.lz(new A.l1V(b7,u),b7.a.c.a.e.$0(),s,y.k)
s=new A.l3a()
b3=new G.cp(A.nJ7(b7),b7.w)
b4=new G.cp(A.nJq(b7),b7.y)
q=b7.a.c.b.b
p=$.dz()
n=new E.e(q).gcw()[B.b8(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new E.e(q).hP(p)
q=b7.c
q.toString
q=D.bE(q)
if(q==null)q=$.bC()
j=b7.c
j.toString
j=D.bE(j)
if(j==null)j=$.bC()
j=B.d(n+m+p,b5,b5,b5,b5,b5,b5,b5,b5,b5,q.b.e.u(j.a.cy),b5,b5,b5,b5,b5)
q=new E.e(b7.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
p=b7.c
p.toString
p=D.bE(p)
q=B.a([B.i(B.a([j,B.J(b5,b5,b5,B.d(q,b5,b5,b5,b5,b5,b5,b5,b5,b5,(p==null?$.bC():p).b.b,b5,b5,b5,b5,b5),!1,b5,b5,b5,b5,b5,!1,b5,!1,b5,b5,!0,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,C.o,b5)],r),C.v,b5,C.b,C.j,4,C.c)],r)
if(x)C.d.D(q,B.a([U.lA(b5,B.a([new U.fo(b5,b5,B.a([b3,C.an,b4],r))],y.S),A0.nF,Q.dz,Q.fC),A.nIx(b7,l,b1,t.length!==0),F.C(B.a([F.Q(s.$1(B.a([a5,a8],r)),1),F.Q(b2,1)],r),C.v,b5,C.b,C.j,24,b5,b5)],r))
else C.d.D(q,B.a([b3,b4,B.jO(l,b7.x,b5,b5),a5,b1,b2,a8],r))
return s.$1(q)},
$S:10}
A.l1R.prototype={
$1(d){return d.y},
$S:z+1}
A.l1S.prototype={
$0(){return this.a.bJ(H.dg)},
$S:0}
A.l1T.prototype={
$0(){return this.a.bJ(H.fz)},
$S:0}
A.l1U.prototype={
$0(){return this.a.dE(this.b)},
$S:0}
A.l1V.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new E.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fd(j.a.c.z.a[0]))h.push(D.yx(!1,k,k,!1,k,k,k,B.d(new E.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a0(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new G.a1(w,x),u=y.O,t=this.b,s=e.b;v.B();){r=v.c
r=r>=0?new B.w(x+r,w.gF()):B.M(B.X())
q=r.b
p=q.a
switch(p[1].a){case 0:o=R.cM
break
case 1:o=AN.lc
break
case 2:o=Ak.ys
break
case 3:o=Ai.jS
break
default:o=k}n=j.a.c
n=new E.e(n.b.b).lv(q,n.d6(p[3]))
m=j.a.c.b.b
l=E.b_(p[4],m)
p=p[0]
s.toString
p=new E.e(m).pp(p,s)
h.push(new D.C1(new B.O(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.O(l+t+B.kp(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.bZ(o,18,k,k,k,k,k,k,k,k,k,k,k,new G.ax("today-feed-lead-"+r.a,u)),k,k,k,!1,k,!1,k,k))}return D.F9(h,52,i,Bd.rf)},
$S:z+29}
A.l3a.prototype={
$1(d){return B.i(d,C.k,null,C.b,C.j,24,C.c)},
$S:71}
A.kWo.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=o.c
n.toString
n=D.bE(n)
if(n==null)n=$.bC()
x=o.c
x.toString
x=D.bE(x)
if(x==null)x=$.bC()
x=D.it(n.a,x.d.a.d)
o=o.c
o.toString
o=D.bE(o)
o=B.b3((o==null?$.bC():o).d.a.d)
n=y.p
w=B.a([],n)
for(v=G.a0(d.d,0,y.l),u=J.P(v.a),v=v.b,t=new G.a1(u,v),s=d.r;t.B();){r=t.c
r=r>=0?new B.w(v+r,u.gF()):B.M(B.X())
q=B.a([],n)
if(r.a>0)q.push(new D.WH(s==null?52:s,2,p))
q.push(r.b)
C.d.D(w,q)}return new D.fr(x,new B.h2(o,p,C.at,B.i(w,C.k,p,C.cO,C.f,0,C.c),p),d.a)},
$S:z+30}
A.kWp.prototype={
$3$level(d,e,f){var x=f?Q.fC:Q.mR
return U.lA(null,B.a([new U.fo(null,null,B.a([d,C.an,e],y.p))],y.S),A0.nF,Q.dz,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:196}
A.kXd.prototype={
$2(d,e){var x=y.be
return new D.ub(this.a,Au.DN(C.J,new B.aH(this.b,null),null,new B.bl(y.m.a(e.a),new B.bq(0.96,1,x),x.l("bl<bN.T>"))),null)},
$S:z+31}
A.kYe.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.kYG.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new E.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new E.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.nIU(t,new A.kZf(r,t,48*C.i.H(s,1,1.6),s,v.d,v.e)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.or(u)
t.z=s.giV()
t.X()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.kZf.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.De(B.d(new E.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.kZ6(d),!1,!1)],y.K),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new A7.bY(E.b_(t.b,s.b.b),q,q,q,q,B.a([s.ci(t.d)],v),q,!0,t.a))}x=r.f
return D.cxK(m,A7.r4(!0,j,q,new A.kZ7(n),new A.kZ8(n),q,q,new A.kYP(n,x,l),new A.kYQ(x),l*k,q,new A.kYR(d),q,p),o)},
$S:z+2}
A.kZ6.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kYR.prototype={
$1(d){var x=B.fC(d.x)
B.aD(this.a,!1).aU(x)
return null},
$S:z+32}
A.kZ8.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bwy(e.a,!0,x,x,e.b,x,x,x,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,x,new A.kYK(e),B7.jf,!1,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x)},
$S:z+33}
A.kYK.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.kZ7.prototype={
$1(d){var x=null
return new B.n(AE.aW,B.d(new E.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.kYP.prototype={
$3(d,e,f){var x,w,v=null,u=B.d(e.a,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
if(f.k(0,C.t)){x=this.a.a.c.b.b===H.ao?A4.ayv:A4.ay9
x=B.b2(x,v,v,this.b.cy,v,v,v,v,v,v,v,16,v,v)}else x=v
w=B.af(y.cD)
if(f.k(0,C.t))w.E(0,C.U)
if(f.k(0,C.C))w.E(0,C.C)
return D.apz(v,!1,u,w,W.ed(v,v,v,v,v,v,v,v,v,v,v,v,new B.aK(new B.A(0,this.c),y.as),v,v,v,v,v,v,v,v,X.aP,v,v),x)},
$S:z+34}
A.kYQ.prototype={
$3(d,e,f){var x=null
return B.i(B.a([e,new F.au(1,C.S,new D.fr(D.it(this.a,12),new B.n(AR.b4,f,x),x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:122}
A.kXQ.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ad:d.e3(s.a)
x=new E.e(t).oH(s)
u=new E.e(u.a.c.b.b).ph(x)
t=w.e
t=w.d?t.cy:t.dx
return new B.hV(B.J(v,v,v,A8.cO(C.F,B.d(x,M.jE,v,v,v,v,v,v,v,v,w.c.a.wO(t,Y.a5,43,1.12),v,C.T,v,v,v),A5.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.kYf.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.b_(x.c.b,v)}else v=new E.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jC,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:316}
A.kYg.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.kYi.prototype={
$2(d,e){var x,w,v=this,u=null,t=B.b2(Ac.oR,u,u,u,u,u,u,u,u,u,u,14*C.i.H(v.a,1,1.4),u,u),s=v.b.a.c,r=s.b.b,q=D.Mk(!1,B.d(new E.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),t,Ab.hQ,s.goV())
t=v.c.length===0
s=t?u:v.d
x=D.kc(B.d(new E.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,Ab.i8,s)
if(v.e)w=Aa.up(q,u,u,u,x,8)
else{t=t?u:v.d
w=D.Mk(!1,B.d(new E.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),Ad.azd,u,t)}t=e.d<1/0?C.a9:C.S
return B.i(B.a([new F.au(1,t,v.f,u),w],y.p),C.k,u,C.cO,C.f,12,C.c)},
$S:16}
A.l_W.prototype={
$4(d,e,f,g){var x=null,w=this.b
return new D.fr(D.it(this.a,10),new B.n(C.dy,B.J(x,x,x,B.i(B.a([B.d(e,x,x,x,x,x,x,x,x,x,w.r,x,x,x,x,x),A8.cO(C.F,B.d(f,x,x,x,x,x,x,x,x,x,w.c.d4(Y.a5),x,x,x,x,x),A5.aB)],y.p),C.k,x,C.cO,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),x),new G.ax("today-stat-"+d,y.O))},
$S:362}
A.l_Q.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.U(d,C.A)
p=p==null?q:p.gT()
p=(p==null?C.w:p).a7(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).dI(w.gj9().length)
u=new E.e(x.a.c.b.b).b4(r.b)
w=x.a.c.b.b
t=new A.dp3(new E.e(w),r.c,e.b/p<230,q)
p=r.d
s=y.p
s=B.a([U.lA(q,B.a([new U.fo(q,q,B.a([p.$4("tasks",new E.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,p.$4("hours",new E.e(x.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],s))],y.S),Ay.WW,Q.dz,Q.fC)],s)
if(e.d<1/0)s.push(F.Q(t,1))
else{p=B.U(d,C.A)
p=p==null?q:p.gT()
s.push(new B.u(q,136*C.i.H((p==null?C.w:p).a7(1),1,1.5),t,q))}return B.i(s,C.k,q,C.b,C.j,12,C.c)},
$S:16}
A.kWM.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.kWL.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.c
n.toString
n=D.bE(n)
x=(n==null?$.bC():n).a
n=D.it(x,6)
w=x.dx
v=x.a===C.H?0.64:0.52
u=n.HJ(B.y(x.r,w,v))
v=q.b
o=B.d(E.b_(v.b,o.a.c.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
n=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=v.y
if(t)w=W.ed(p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,X.aP,p,new B.aK(B.dp(p,p,w,p,C.kB,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p),y.e))
else w=q.d?W.ed(p,p,p,p,p,p,p,p,new B.aK(x.cy,y.x),p,p,p,p,p,p,p,p,p,p,p,p,X.aP,p,A6.b_J):p
s=t||e.k(0,C.C)?1:0
r=x.k2
s=u.HP(e.k(0,C.t)?r:r.C(0),s)
return D.yx(!1,new D.jW(p,s,B.bi(t?B.b2(R.cM,p,p,x.cy,p,p,p,p,p,p,p,17,p,p):p,24,p),new G.ax("today-plan-lead-"+v.a,y.O)),p,!1,p,w,n,o,p,p)},
$S:z+35}
A.iHl.prototype={
$2(d,e){return d>e?d:e},
$S:37}
A.iAA.prototype={
$2(d,e){var x,w,v,u=null,t=C.i.H(e.b*0.55,0,20),s=this.a,r=s.c,q=r<=0
if(q)x=0
else{w=e.d
r=w*r
x=C.i.H(r<t?t:r,0,w)}r=this.b
w=t/2
v=D.it(r,w)
if(q)s=new B.u(t,2,new B.az(r.dx,!0,u,u),u)
else{q=B.b3(w+2)
s=s.d?AH.dY(r.CW,1,C.K,2):u
w=new B.ac(new B.aj(u,u,s,q,u,u,u,C.V),C.R,new B.u(t,x,new D.fr(D.wn(r,w).o9(0),u,u),u),u)
s=w}return B.R(new B.u(t,u,new D.fr(v,new B.a7(Ar.bj,u,u,s,u),u),u),u,u)},
$S:89}
A.lfy.prototype={
$1(d){return new D.a1V(d,null)},
$S:z+37}
A.lfi.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new E.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.cxK(B.a([new D.De(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lex(d),!1,!1),new D.De(B.d(new E.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.ley(d),!1,!0),new D.De(B.d(new E.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lez(d),!0,!1)],y.K),u,v)},
$S:z+2}
A.lex.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.ley.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.lez.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.lfY.prototype={
$0(){return this.a.bJ(this.b)},
$S:0}
A.le0.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.a,j=k.a.c
if(!j.f){j=j.b.b
x=B.d(new E.e(j).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.apC(D.apH(B.a([D.Mk(!1,B.d(new E.e(j).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.ldb(k))],y.p),l,l,N.EO,x),l,!1,!0,l)}w=B.a4(d,C.af,y.w).w.a.a
j=B.a([],y.d)
for(x=G.a0(B.a([new B.w(k.w,K.aH),new B.w(k.x,K.bs),new B.w(k.y,K.bs),new B.w(k.z,K.aH)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new G.a1(v,x);u.B();){t=u.c
t=t>=0?new B.w(x+t,v.gF()):B.M(B.X())
s=t.a
r=t.b
t=k.a.c.b.b
j.push(new D.a1X(r.a,new E.e(t).gku()[s].a,new E.e(t).gku()[s].b,r.b))}x=k.a.c
v=x.CW
if(w<600)u=K.br
else u=w<1024?K.cP:K.c3
t=x.as
q=B.a([],y.T)
for(p=0;p<4;++p){o=H.bN[p]
n=new E.e(k.a.c.b.b)
m=o.a
q.push(new O.dW([n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][m],new B.bZ(A3.qT[m],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}n=k.a.c.r.a
switch(n){case 0:m=A.nJG(k)
break
case 1:m=A.nGn(k)
break
case 2:m=A.nHd(k)
break
case 3:m=A.nH1(k)
break
default:m=l}return D.mIB(B0.uU(B.J(l,l,l,m,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,l),new A.ldc(k),q,u,l,l,new A.ldd(k),l,new A.ldf(k),n,t==null),x.gq3(),v,j)},
$S:144}
A.ldb.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fm(H.bm)
return null},
$S:0}
A.ldf.prototype={
$1(d){return this.a.bJ(H.bN[d])},
$S:2}
A.ldc.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=f.b,k=l===K.c3,j=l===K.cP,i=f.a,h=i.k(0,C.X)
l=this.a
x=l.c
x.toString
x=D.bE(x)
w=(x==null?$.bC():x).a
if(h)v=k&&w.a===C.H?w.db:w.cy
else v=w.dx
u=B.n1(e.b,new B.bf(20,m,m,m,m,v,m,m,m),m)
x=e.a
l=l.c
if(k){l.toString
l=D.bE(l)
l=(l==null?$.bC():l).b.e}else{l.toString
l=D.bE(l)
l=(l==null?$.bC():l).b.r}l=D.L5(l.u(v),w)
t=B.d(x,m,m,m,m,m,m,m,m,m,l,k?C.W:C.a1,m,m,m,m)
if(!k)s=D.it(w,14)
else s=h?D.ecJ(w,m,12):D.bjZ(w,m,1,0,12)
r=w.b.C(0)
l=h||i.k(0,C.C)||i.k(0,C.U)?s:D.t9(r,m,m,C.D,C.D,v,C.D,0,0,C.D,r,14,N.l7,m,m,m,r,0)
q=w.k2
p=l.rG(i.k(0,C.t)?q:q.C(0))
l=k?12:1
q=k?10:6
o=y.p
if(k)o=F.C(B.a([u,F.Q(t,1)],o),C.h,m,C.b,C.j,12,m,m)
else{o=B.a([u],o)
if(!j)o.push(t)
o=B.i(o,C.h,m,C.b,C.f,2,C.c)}n=new B.n(AV.eY,new D.fr(p,new B.n(new B.K(l,q,l,q),o,m),m),m)
return j?D.mlM(n,x):n},
$S:z+38}
A.ldd.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=e.a
if(l===K.br){l=this.a
x=l.c
x.toString
x=D.bE(x)
w=(x==null?$.bC():x).b.r
x=B.a([],y.t)
for(v=y.I,u=y.w,t=0;t<4;++t){s=H.bN[t]
r=new E.e(l.a.c.b.b)
r=[r.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),r.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),r.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s.a]
q=d.q(v).w
p=B.a4(d,C.A,u)
p=p==null?m:p.w
p=p==null?m:p.gT()
if(p==null)p=C.w
x.push(C.i.c9(Ah.jU(m,new B.bQ(r,m,m,C.a2,m,m,m,m,m,m,w),q,p)+18))}o=C.d.cI(x,new A.lcE((B.a4(d,C.af,u).w.a.a-8)/4))
l=B.a([],y.p)
for(v=e.b,t=0;t<4;++t){s=H.bN[t]
u=o?1:x[s.a]
l.push(new F.bv(u,C.a9,v[s.a],m))}return D.bvu(G.eC(!0,new B.n(AG.oM,F.C(l,C.h,m,C.b,C.j,0,m,m),m),!0,!1,C.G,!0,!1),C.f4)}n=l===K.c3
l=n?240:68
x=n?15:8
v=n?C.F:C.J
u=this.a
r=u.c
if(n){r.toString
r=D.bE(r)
if(r==null)r=$.bC()
u=u.c
u.toString
u=D.bE(u)
if(u==null)u=$.bC()
u=B.d("Stint",m,m,m,m,m,m,m,m,m,D.L5(r.b.c,u.a),m,m,m,m,m)}else{r.toString
u=D.bE(r)
u=B.b2(B1.qB,m,m,(u==null?$.bC():u).a.cy,m,m,m,m,m,m,m,m,m,m)}u=B.a([new B.u(m,56,new B.n(new B.ai(x,0,8,0),new B.a7(v,m,m,u,m),m),m),Y.bq],y.p)
C.d.D(u,e.b)
return new B.u(l,m,D.bvu(G.eC(!0,new B.n(B2.mq,B.i(u,C.k,m,C.b,C.j,0,C.c),m),!0,!1,C.G,!0,!0),C.f5),m)},
$S:z+39}
A.lcE.prototype={
$1(d){return d<=this.a},
$S:43}
A.lgi.prototype={
$3(d,e,f){return new E.e(this.a.a.c.b.b).b4(C.i.a4(d*60))},
$S:z+40}
A.k98.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfZ().b,u=new A.k99(w),t=new A.k9a(v),s=t.$1(C.ae),r=t.$1(C.H),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.H
break}return D.mIe(q,new A.k95(w,v),r,!1,x,new B.lu(v.b.b,x,x),x,new A.k96(u),new A.k97(u),M.io,s,"Stint")},
$S:z+41}
A.k99.prototype={
$1(d){var x=this.a
return new A.ca5(x.gfZ(),x.e)},
$S:7}
A.k9a.prototype={
$1(d){var x=this.a,w=D.nbV(x.r,x.f,d)
if(x.c)return w.lu(Bh.hA)
return w},
$S:z+42}
A.k96.prototype={
$1(d){return B.a([A.mtS(this.a)],y.ci)},
$S:145}
A.k97.prototype={
$1(d){return A.mtS(this.a)},
$S:93}
A.k95.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a4(d,t,y.w).w,q=s.d
if(q==null){q=B.U(d,C.A)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c9(q)
q=r.pa(!0,q)
r=this.a
x=B.ay(y.c7,y.aI)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cZ,!u,!1,!1,u,C.aO),new A.k93(r))}e.toString
return new P.hr(s,B.hq(Bg.FA(new AM.hu(x,e,t),new A.k94(r)),q),t)},
$S:z+28}
A.k94.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.ig()},
$S:0}
A.k93.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hC()},
$S:0}
A.lrr.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function aliases(){var x=A.c1J.prototype
x.bnr=x.aT
x.bns=x.av})();(function installTearOffs(){var x=a._instance_0u
x(A.bQq.prototype,"gik","cj",7)
var w
x(w=A.bja.prototype,"giq","hC",6)
x(w,"giz","eK",7)
x(w,"glm","ig",6)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.c1J,F.ip)
w(A.cKX,A.c1J)
w(A.cKK,A.cKX)
v(B.dR,[A.fNK,A.hOJ,A.hNY,A.hO_,A.kyW,A.kAM,A.kC6,A.kub,A.kuc,A.ktZ,A.kud,A.ktf,A.ksX,A.ktg,A.kth,A.kA_,A.kzQ,A.kzo,A.kzv,A.kyF,A.kvo,A.kvn,A.kvm,A.kvl,A.kwL,A.kwM,A.lqi,A.kPv,A.kJW,A.kJY,A.kLf,A.kKD,A.kLp,A.kOS,A.kOE,A.kLW,A.kLV,A.kLU,A.kLS,A.kLR,A.ifq,A.ifp,A.ifo,A.l3K,A.l1S,A.l1T,A.l1U,A.kYG,A.kZ6,A.kWM,A.lex,A.ley,A.lez,A.lfY,A.ldb,A.k94,A.k93])
w(A.crn,B.bb)
v(B.k,[A.bQa,A.aNz,A.bHF,A.ca5])
v(B.m,[A.bQq,A.bQF,A.bja,A.dVD])
v(B.dX,[A.i8q,A.i8r,A.idI,A.id7,A.i9S,A.i9R,A.hOe,A.kEi,A.kE5,A.kDk,A.kCS,A.kC7,A.kAH,A.kwK,A.kwn,A.ljs,A.kPa,A.kJX,A.kNG,A.kNI,A.igd,A.l2J,A.l1V,A.kXd,A.kZ8,A.kYg,A.kYi,A.l_Q,A.iHl,A.iAA,A.le0,A.ldd,A.k98,A.k95])
v(B.db,[A.i8Y,A.i8Z,A.icN,A.icO,A.icP,A.i9s,A.i9t,A.icQ,A.icR,A.icS,A.icT,A.icU,A.i9Q,A.hOm,A.hNZ,A.jEZ,A.kEF,A.kEE,A.kEv,A.kDp,A.kDo,A.kDm,A.kDn,A.kAc,A.kC1,A.kAN,A.kC2,A.kC3,A.kAK,A.kC4,A.kAJ,A.kC5,A.kAI,A.ktc,A.kte,A.kuR,A.kzK,A.kx6,A.kvV,A.kvX,A.kvY,A.kvZ,A.kxk,A.kwo,A.lqK,A.lqJ,A.lqj,A.lqL,A.lqh,A.kPu,A.kJo,A.kJn,A.kKM,A.kKL,A.kOY,A.kOl,A.kNB,A.kNC,A.kNE,A.kNF,A.kNH,A.ifP,A.ifQ,A.ifR,A.l1R,A.l3a,A.kWo,A.kWp,A.kYe,A.kZf,A.kYR,A.kYK,A.kZ7,A.kYP,A.kYQ,A.kXQ,A.kYf,A.l_W,A.kWL,A.lfy,A.lfi,A.ldf,A.ldc,A.lcE,A.lgi,A.k99,A.k9a,A.k96,A.k97,A.lrr])
v(B.j,[A.bNA,A.dp3,A.dl6])
w(A.c9B,B.jf)
w(A.biF,B.rv)
x(A.c1J,B.bM)})()
B.cy(b.typeUniverse,JSON.parse('{"cKK":{"ip":[],"bM":["ip"],"N":[],"aZ":[]},"cKX":{"ip":[],"bM":["ip"],"N":[],"aZ":[]},"crn":{"bb":[],"aU":[],"b":[]},"bQa":{"k":[],"b":[]},"aNz":{"k":[],"b":[]},"bQF":{"m":["aNz"]},"bja":{"m":["ca5"]},"bHF":{"k":[],"b":[]},"ca5":{"k":[],"b":[]},"bQq":{"m":["bQa"]},"bNA":{"j":[],"b":[]},"c9B":{"jf":[]},"biF":{"rv":[]},"dp3":{"j":[],"b":[]},"dl6":{"j":[],"b":[]},"dVD":{"m":["bHF"]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cw<r>"),h:x("eR"),k:x("aX"),I:x("e3"),C:x("Dh<ep>"),J:x("Dh<z>"),V:x("qW<eR>"),q:x("qW<ek>"),o:x("qW<l>"),f:x("qW<en>"),_:x("qW<eo>"),n:x("qW<r>"),D:x("F8"),E:x("o<Jv>"),M:x("o<apv>"),K:x("o<De>"),u:x("o<Ml>"),G:x("o<a1S>"),P:x("o<Dh<ep>>"),Q:x("o<Dh<z>>"),Z:x("o<qW<eR>>"),a:x("o<qW<ek>>"),g:x("o<qW<l>>"),Y:x("o<qW<en>>"),j:x("o<qW<eo>>"),cT:x("o<qW<r>>"),F:x("o<C2>"),cl:x("o<Qw>"),ad:x("o<Mr>"),d:x("o<a1X>"),R:x("o<fx>"),c:x("o<bY>"),T:x("o<dW>"),U:x("o<+(dP<m<k>>,jw)>"),L:x("o<+label,run(l,~())>"),ci:x("o<d5<@>>"),s:x("o<l>"),S:x("o<fo>"),p:x("o<b>"),cw:x("o<r>"),t:x("o<x>"),r:x("ak<fh>"),z:x("ak<m<k>>"),c1:x("ak<bQF>"),bq:x("ak<bja>"),w:x("eU"),W:x("ep"),b:x("+(dP<m<k>>,jw)"),b0:x("+at,kind,minutes,person,subject(aX,p8,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),c7:x("fZ"),cN:x("q9"),v:x("DS"),aa:x("ek"),N:x("l"),B:x("en"),A:x("eo"),be:x("bq<r>"),aF:x("lP<l>"),O:x("ax<l>"),cb:x("ax<l?>"),l:x("b"),cD:x("V"),x:x("aK<f?>"),as:x("aK<A?>"),e:x("aK<aC?>"),bw:x("bbU"),y:x("z"),i:x("r"),bL:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){L.crr=new D.WH(0,2,null)
L.ds5=new B.bZ(At.je,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dsd=new B.bZ(Am.JR,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dsn=new B.bZ(R.cM,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dsQ=new B.bZ(R.fJ,18,null,null,null,null,null,null,null,null,null,null,null,null)
L.dtk=new B.bZ(Ai.jS,null,null,null,null,null,null,null,null,null,null,null,null,A6.b_r)
L.crZ=new D.apE(null,25,null)
L.e88=new B.n(I.b7,L.crZ,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"ok0","nh6",()=>{var w,v,u,t,s=B.a([],B.L("o<oF>"))
for(w=$.mzD(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.x0(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["NIT805ahhTZpckugjzNMBtp3zMc="]=a.current})($__dart_deferred_initializers__);