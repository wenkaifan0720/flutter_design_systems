((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Aj,A1,Ak,Al,A2,G,P,Am,A3,A4,An,Ao,Ap,Aq,Ar,As,At,Au,Av,Aw,V,A5,Ax,Ay,A={cY2:function cY2(d,e,f,g,h){var _=this
_.bW=d
_.bP=e
_.cf=f
_.cJ=null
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
_.dx=$},hbl:function hbl(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cYg:function cYg(){},cdz:function cdz(){},cE0:function cE0(d,e,f){this.e=d
this.c=e
this.a=f},
nOv(d){var x,w,v,u,t,s=null,r=T.wf(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).aX(q)
w=new E.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).aX(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=K.dS
break A}t=K.eS
break A}r=A.nbw(u,v?s:new E.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).aX(o)
u=new E.e(d.a.c.b.b).mF(o)
return B.a([r,A.nbw(s,s,new E.e(d.a.c.b.b).pZ(n),w,s,x,u)],y.cl)},
ox0(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pg(x.gpz(),t)
x=A.nbw(u,u,new E.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nOa(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=T.wd(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).glb()
s=T.we(s)
return B.h(B.a([D.b4o(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),D.cKk(new D.bEB(t.c,t.a,t.b,p,0,60,r,s,x),x,I.b3,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nNR(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new E.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=D.bH(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.bF():m).b.f,w,w,w,w,w))}else{o=new E.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=D.bH(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.bF():m).b.f,w,w,w,w,w)
n=d.a.c
m=new E.e(n.b.b).j(v,u,t,s)
n=T.wb(n)
x=d.a.c
C.d.D(p,B.a([o,new D.bEW(n,m,new A.kfN(d),new E.e(x.b.b).glb(),T.wc(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([D.b4o(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),D.cKk(p,w,I.b3,w)],q),C.k,w,C.b,C.j,0,C.c)},
oAA(d){var x=null
return B_.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.llL(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.llM(d),y.H)},
oA_(d){return new A.lf2(d)},
nQ6(d){var x
d.e.fK(I.ds)
x=d.a.c
new A.lgv().$1(x.c)
x.W()},
oAj(d){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gjo(),j=J.hg(d.a.c.z.a[3])&&l.gne()
m=d.a.c
x=m.b.b
w=B.d(new E.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=y.p
u=D.b4v(B.a([D.fpM(B7.v9,n,m.gdU(),n,new E.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giC()],v),n,w)
w=d.a.c.b.b
w=B.a([D.nzv(d.e,new E.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.liM(d),new E.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aI(new A.liN(d,l),n)],v)
if(l.gj_()>0){m=B.a([],v)
x=l.a
if(x!==M.fm)m.push(D.nzk(B.d(new E.e(d.a.c.b.b).tk(x),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.liO(d),!0))
for(x=l.d,x=x.gaN(x);x.B();){t=x.gF()
m.push(new D.a4e(new B.N(d.a.c.c4(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.liP(d,t),n))}for(x=l.e,x=x.gaN(x);x.B();){t=x.gF()
m.push(new D.a4e(new B.N(d.a.c.cX(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.liQ(d,t),n))}w.push(Ag.i3(m,I.av,8,8))}if(d.a.c.e)w.push(A.oyS(d))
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
if(j){t=A.oA_(d)
v.push(D.kN(B.d(new E.e(d.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,t))}r=D.atU(v,n,m,N.FQ,x)
m=d.a.c
if(m.y!==M.eq){x=B.aL(w,y.l)
x.push(d.jS(new A.liR(r)))
return D.nbu(A.atP(B.h(x,C.k,n,C.b,C.j,12,C.c),n,!1,!0,u),m.gdU())}m=d.c
m.toString
q=B.a2(m,n,y.w).w
m=q.a.a
if(m>=1024)p=32
else p=m>=600?24:16
m=d.c
m.toString
m=D.bH(m)
if(m==null)m=$.bF()
x=d.c
x.toString
x=D.bH(x)
if(x==null)x=$.bF()
o=D.iU(m.a,x.d.a.d)
x=d.c
x.toString
x=D.bH(x)
m=(x==null?$.bF():x).d.a.d
x=d.a.c
return D.nbu(A.atP(new G.a5(new A.liT(p,d,q,w,k,r,o,new B.aj(m,m)),n),n,!0,!1,u),x.gdU())},
oyS(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nPA(d,V.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.frQ(B.d(new E.e(m.b.b).on(V.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,N.L2),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(I.L,B.a([m,D.Gu(Ak.v8,p,x.gom(),p,new E.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.ax,C.y,I.L,8,8,p)
m=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.E)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mA(o)
q.D(0,r.d)
r=new V.lE(q,u).gaf(0)===0?p:s.d
v.push(new D.KZ(s.a,r,s.e,p))}return F.bc(I.fn,B.a([x,D.nbo(!0,v,m)],w),I.ax,C.y,I.L,8,8,p)},
oz6(d,e){var x,w,v,u,t,s,r=null,q=e.a,p=y.N,o=B.cu([q],p),n=d.a.c
if(n.e)x=V.fI(n.d,p).a.k(0,q)
else{p=n.as
x=(p==null?r:p.b.a)===q}p=d.a.c
if(p.e)p=B.b6(x?Ao.ty:Ac.pj,r,r,r,r,r,r,r,r,r,r,r,r,r)
else p=new B.a6(!0,new D.Et(p.cX(e.e),r,32,r,r),r)
n=d.a.c
w=B.d(E.aW(e.b,n.b.b),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
n=n.c4(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
t=D.zv(!1,p,new A.l9q(d,e),x,!1,r,B.d(n+u+new E.e(v).hI(e.f),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),w,r,r)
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
v=B.b6(P.cW,r,r,r,r,r,r,r,r,r,r,r,r,r)
p.toString
w=B.a([F.R(D.nzy(t,B.a([new D.Oc(n,new A.l9r(d,o,e),v,!1),new D.Oc(B.d(new E.e(w.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),new A.l9s(d,o),B.b6(Af.nk,r,r,r,r,r,r,r,r,r,r,r,r,r),!0)],y.ad)),1)],y.p)
if(!d.a.c.e)w.push(new B.n(AW.mi,A.ozf(d,o,q),r))
return F.C(w,C.h,r,C.b,C.j,0,r,r)},
nPA(d,e){var x,w,v,u=null,t=e.gf9(e)&&J.n9(d.a.c.z.a[3],new A.l8g(e)).cK(0,new A.l8i()),s=d.a
if(t){x=s.c
w=new E.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=s.c
w=new E.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=D.cKx(B.b6(P.cW,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,x,new A.l8j(d,e,t))
s.toString
w=w.b.b
s=B.d(new E.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
s=D.cKx(B.b6(AV.G_,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,s,new A.l8k(d,e))
w=B.d(new E.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
return B.a([x,s,D.cKx(B.b6(Af.nk,u,u,u,u,u,u,u,u,u,u,u,u,u),!0,w,new A.l8l(d,e))],y.G)},
ozf(d,e,f){var x=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.nzr(!0,new A.la4(d,f),A.nPA(d,e),x)},
bpZ(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpZ=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bpZ)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpZ,w)},
nPV(d,e){return A.bpZ(d,e,new A.lgg(d,e))},
ejt(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejt=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.nkk(null,new A.lfG(d),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejt)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpZ(d,e,new A.lfH(d,e,u)),$async$ejt)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejt,w)},
laB(d){return A.ozs(d)},
ozs(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$laB=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.nkk(new A.ld6(u,d),new A.ld7(u,d),new E.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new E.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$laB)
case 2:return B.ap(null,w)}})
return B.aq($async$laB,w)},
ozJ(d){return new A.leJ(d)},
oGj(d){return new G.a5(new A.m3O(d),null)},
nkk(d,e,f,g,h,i){var x,w,v=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.d(h,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=d==null?v:new A.mbR(d,i)
return D.exo(new A.mbT(e),g,w,x,i)}return D.n1D(new A.mbU(d,h,e,f,i),g,i)},
oBx(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=A9.eM[x]
v=new E.e(d.a.c.b.b)
q.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.nby(new A.lxZ(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.b4v(B.a([d.giC()],r),t,q)
r=d.c
r.toString
r=B.a2(r,C.aa,y.w).w
return A.atP(A.ni1(d,d.jS(new A.lxI(u,d,s))),t,r.a.a>=1024,!0,q)},
nQy(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qg(w.Q)
w=d.a.c.b.b
return F.C(B.a([D.Gu(Aq.G2,x,new A.lrx(d),x,new E.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.R(B.J(x,x,x,new B.a6(!0,new G.a5(new A.lry(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.Gu(Ar.TM,x,new A.lrz(d),x,new E.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
oAV(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
a4.toString
a4=D.bH(a4)
if(a4==null)a4=$.bF()
x=a5.a.c
w=x.Q
v=x.ml(w)
x=a5.c
x.toString
x=B.S(x,C.z)
x=x==null?a3:x.gS()
u=(x==null?C.w:x).Z(1)>=1.6
if(v.length===0)return D.atU(C.aC,Aw.tz,a3,N.FQ,B.d(new E.e(a5.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))
x=a5.a.c.pt(w,a6)
t=B.a([],y.u)
for(s=a5.a.c.nj(w),r=s.length,q=y.p,p=y.R,a4=a4.a.dx,o=0;o<s.length;s.length===r||(0,B.H)(s),++o){n=s[o]
m=new E.e(a5.a.c.b.b).ni(n)
if(u)l="\n"
else l=a5.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).aX(k.hq(w)[B.b5(n)-1])
l=B.a([new B.bQ(l+k,a3,a3,C.a2,a3,a3,a3,a3,a3,a3,new B.aD(!0,a4,a3,a3,a3,a3,a3,C.aF,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],q)
for(j=C.d.gaN(v),i=new B.mc(j,new A.lqR(n));i.B();){h=j.gF()
g=a5.a.c.b.b
f=h.a
e=E.aW(f[3],g)
g=new E.e(g).fO(f[5])
d=new E.e(a5.a.c.b.b).fO(f[1])
a0=a5.a.c
a1=a0.b.b===H.ao?"\u060c ":" \xb7 "
a0=a0.c4(f[4])
a2=u?"\n"+new E.e(a5.a.c.b.b).aX(f[1]-f[5]):""
f=u?a3:new B.N(new E.e(a5.a.c.b.b).aX(f[1]-f[5]),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
k.push(new D.D7(new B.N(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.N(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,a3,f,a3,!1,a3,!1,a3,a3))}t.push(new D.O6(new B.N(a3,new B.bQ(m,l,a3,C.a2,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.h(k,C.k,a3,C.b,C.j,0,C.c),!1,a3,n,a3))}return D.nzg(t,x,Be.dF,!0,new A.lqS(a5,w),y.k)},
ls7(d){var x=0,w=B.ar(y.H),v,u,t
var $async$ls7=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.nkk(new A.lsu(d,u),new A.lsv(d,u),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$ls7)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.n1H(t,B.d(new E.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$ls7,w)},
nQH(d){return new A.lt4(d)},
oB4(d){return new A.lte(d)},
lwO(d){var x=0,w=B.ar(y.H),v
var $async$lwO=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(D.n1D(new A.lxk(d),v,y.y),$async$lwO)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fe(H.bj)}return B.ap(null,w)}})
return B.aq($async$lwO,w)},
oBj(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.lwA(),a7=new E.e(a5.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
a4=a4.cX("maya")
x=B.d(a8.a.c.cX("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.zv(!1,new D.Et(a4,g,32,g,g),g,!1,g,g,B.d(new E.e(w).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g)
w=B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.Gw(B.a([x,D.zv(!0,B1.G6,A.oB4(a8),!1,!1,g,g,w,g,g)],a4),g,a7,g)
a7=a8.a.c.b.b
w=new E.e(a7).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a7=new E.e(a7).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.Z)
for(t=y.V,s=0;s<3;++s){r=M.ix[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.rz(r,new B.N([q.j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.b4q(u,a7,new A.lw5(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.n
x=B.a([new D.rz(0,B.d(new E.e(x).j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.cT)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.dI(C.i.a1(o*100))
l=m+"%"
x.push(new D.rz(o,new B.N(n.j(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.b4q(x,u,new A.lw6(a5),t,y.i))
u=new E.e(a8.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.a)
for(p=y.q,s=0;s<4;++s){k=H.i9[s]
q.push(new D.rz(k,new B.N(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.b4q(q,u,new A.lw7(a5),t,y.aa))
t=a8.a.c.b.b
q=D.atL(new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),!0)
p=a5.c
n=new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.J
j=D.Gw(B.a([a7,x,u,a6.$1(B.h(B.a([q,D.nbv(!0,new A.lw8(a5),B.a([new D.Ex(!1,B.d(new E.e(t).j(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.Ex(!0,B.d(new E.e(t).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.Q),p,n,y.y)],a4),C.k,g,C.b,C.j,5,C.c))],a4),0,w,g)
w=a8.a.c.b.b
n=new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3)
p=a5.e
i=D.Gw(B.a([a6.$1(D.nzu(new A.lw9(a8),5,60,5,new A.lwa(a5),new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n,g)
n=a8.a.c.b.b
p=new E.e(n).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
h=D.Gw(B.a([D.zv(!1,Ay.xc,g,!1,g,g,g,B.d(new E.e(n).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g)],a4),g,p,g)
p=B.d(new E.e(a8.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.b4v(B.a([a8.giC()],a4),g,p)
a4=a8.c
a4.toString
a4=B.a2(a4,C.aa,y.w).w
return A.atP(A.ni1(a8,new G.a5(new A.lwc(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
nRf(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
oE9(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.b4v(B.a([D.Gu(B8.C9,x,d.giq(),x,new E.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.cp(d.giC(),d.z)],y.p),x,v)
w=d.c
w.toString
w=B.a2(w,C.aa,y.w).w
return A.atP(A.ni1(d,d.jS(new A.lNX(d))),x,w.a.a>=1024,!0,v)},
ni1(d,e){var x,w,v,u=null,t=d.c
t.toString
x=y.w
if(!(B.a2(t,C.aa,x).w.a.a>=1024))return e
t=d.c
t.toString
w=B.a2(t,u,x).w
x=w.a.a
if(x>=1024)v=32
else v=x>=600?24:16
return new B.a7(C.N,u,1,new B.t(new B.D(0,1136+2*v,0,1/0),new B.n(new B.K(v,24,v,32+w.r.d),e,u),u),u)},
oCR(d,e,f,g){var x,w=null,v=new A.lF_(d),u=new A.lF0(),t=e.e
t.toString
t=D.b4o(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
x=f.e
x.toString
return B.h(B.a([u.$2(t,D.b4o(B.d(x,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))),u.$3$level(B.iy(v.$1(e),d.x,w,w),v.$1(f),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oDf(d,e){var x,w,v,u=null,t=d.c
t.toString
x=D.bH(t)
if(x==null)x=$.bF()
t=d.c
t.toString
w=B.aB(t,!0)
t=D.bH(t)
t=(t==null?$.bF():t).w.gnW()
v=d.c
v.toString
v=D.bH(v)
return w.dK(O.tW(u,u,x.a.k4,u,u,new A.lFT(x,e),u,u,!0,u,1,!1,new O.ch(t.a,(v==null?$.bF():v).w.gnW().b),u,u,u,1400,y.N))},
oDx(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lH2(j),v),v.l("b7.E"))
w=d.c
w.toString
w=D.bH(w)
t=(w==null?$.bF():w).a
w=d.c
w.toString
w=D.bH(w)
s=(w==null?$.bF():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.w:w).Z(1)
w=new A.lGx(d,j,s,x,t)
v=d.c
v.toString
v=D.bH(v)
v=D.iU(t,(v==null?$.bF():v).d.a.d)
p=d.a.c.b.b===H.ao?1:2.5
o=C.i.G(q,1,1.35)
p=B.eD(B.b9(new D.kt(l,x?D.xD(t,l):D.iU(t,l),l,l),10*o,AN.nz),new B.p(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.cy:t.dx
m=y.p
n=F.C(B.a([p,new F.au(1,C.R,B.d(o,AO.m8,l,l,l,l,l,l,l,l,s.e.u(n),l,l,l,l,l),l)],m),C.h,l,C.b,C.j,8,l,l)
p=i==null?l:i.a
o=d.c
o.toString
o=O.bS(o)!==K.ab?C.ac:AG.ir
p=B.a([n,O.fn(new A.lH3(x,d,i,s),l,C.dt,o,new G.ax(p,y.cb),l,new B.k2(t.dx,t.db),y.d1)],m)
if(x)p.push(B.d(d.a.c.c4(i.d)+A.nRf(d)+new E.e(d.a.c.b.b).oo(j.a),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))
else{if(r!=null){o=r.a
o=o[1]===H.ld&&o[3]==="maya"}else o=!1
if(o){o=d.a.c
p.push(B.d(new E.e(o.b.b).l5(r,o.cX(r.a[3])),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}p=B.h(p,C.k,l,C.b,C.j,4,C.c)
o=d.a
if(k)k=w.$1(o.c.a.e.$0())
else{k=o.c.jw(C.eJ)
k=Q.lm(new A.lH4(w),d.a.c.a.e.$0(),k,y.k)}return new G.a5(new A.lH5(q,d,u,new A.lHw(x,d,q,u,t),x,new D.fL(v,new B.n(A1.ni,B.h(B.a([p,k],m),C.k,l,C.cU,C.j,8,C.c),l),AL.lc)),M.iN)},
oDT(d){var x,w=$.dn(),v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0),u=d.a.c.jc(v),t=d.a.c.hq(v)
w=d.c
w.toString
w=D.bH(w)
if(w==null)w=$.bF()
x=d.c
x.toString
x=D.bH(x)
if(x==null)x=$.bF()
return new G.a5(new A.lJQ(d,u,t,new A.lK4(w.a,x.b)),null)},
oD_(d,e){var x,w,v,u,t=null,s=d.a.c,r=s.z.a[4]
r=r==null?t:r.b
x=e.a
w=r===x
v=s.c4(e.d)
u=w?v+A.nRf(d)+new E.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
return O.bB(t,!1,new A.lFq(d,e,u,w),e.y,t,!0,t,!0,t,t,!1,new G.ax("plan-"+x,y.O),!0,C.r,!1,t,t,t,new A.lFr(d,e),t,K.em,!1,t,E.aW(e.b,d.a.c.b.b)+", "+u,t,t,t,t)},
mZ1(d){var x=0,w=B.ar(y.l),v
var $async$mZ1=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(D.o2O(),$async$mZ1)
case 3:v=new A.bRs(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZ1,w)},
nky(d){return AB.zH(new A.mcB(d),C.ac,null,C.ac,y.H)},
c_O:function c_O(d,e,f){this.c=d
this.d=e
this.a=f},
c03:function c03(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEx:function iEx(d){this.a=d},
iEy:function iEy(d){this.a=d},
iF7:function iF7(d){this.a=d},
iF9:function iF9(d){this.a=d},
iKc:function iKc(d,e){this.a=d
this.b=e},
iJQ:function iJQ(d,e,f){this.a=d
this.b=e
this.c=f},
iGz:function iGz(d){this.a=d},
iGo:function iGo(d){this.a=d},
iGp:function iGp(d,e){this.a=d
this.b=e},
iGr:function iGr(d,e){this.a=d
this.b=e},
iGy:function iGy(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iFJ:function iFJ(d,e){this.a=d
this.b=e},
iFK:function iFK(d,e){this.a=d
this.b=e},
iGs:function iGs(d,e){this.a=d
this.b=e},
iGt:function iGt(d,e){this.a=d
this.b=e},
iGu:function iGu(d,e){this.a=d
this.b=e},
iGv:function iGv(d,e){this.a=d
this.b=e},
iGw:function iGw(d,e){this.a=d
this.b=e},
iGx:function iGx(d){this.a=d},
bYj:function bYj(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
iis:function iis(d,e){this.a=d
this.b=e},
ii5:function ii5(d,e){this.a=d
this.b=e},
ihY:function ihY(d,e){this.a=d
this.b=e},
ihI:function ihI(d,e){this.a=d
this.b=e},
ihH:function ihH(d,e){this.a=d
this.b=e},
ihJ:function ihJ(d,e){this.a=d
this.b=e},
kfN:function kfN(d){this.a=d},
llM:function llM(d){this.a=d},
llL:function llL(d){this.a=d},
llA:function llA(d){this.a=d},
lll:function lll(d){this.a=d},
ll6:function ll6(d){this.a=d},
lkn:function lkn(d){this.a=d},
lkm:function lkm(d,e){this.a=d
this.b=e},
lkk:function lkk(){},
lki:function lki(d,e){this.a=d
this.b=e},
ljH:function ljH(d,e){this.a=d
this.b=e},
lkl:function lkl(d){this.a=d},
lf2:function lf2(d){this.a=d},
lgv:function lgv(){},
liM:function liM(d){this.a=d},
lhj:function lhj(d){this.a=d},
liN:function liN(d,e){this.a=d
this.b=e},
lhi:function lhi(d){this.a=d},
liO:function liO(d){this.a=d},
lhh:function lhh(){},
liP:function liP(d,e){this.a=d
this.b=e},
lhg:function lhg(d){this.a=d},
liQ:function liQ(d,e){this.a=d
this.b=e},
lhe:function lhe(d){this.a=d},
liR:function liR(d){this.a=d},
liT:function liT(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
lhd:function lhd(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l9q:function l9q(d,e){this.a=d
this.b=e},
l9r:function l9r(d,e,f){this.a=d
this.b=e
this.c=f},
l94:function l94(d,e,f){this.a=d
this.b=e
this.c=f},
l9s:function l9s(d,e){this.a=d
this.b=e},
l8g:function l8g(d){this.a=d},
l8i:function l8i(){},
l8j:function l8j(d,e,f){this.a=d
this.b=e
this.c=f},
l80:function l80(d,e,f){this.a=d
this.b=e
this.c=f},
l8k:function l8k(d,e){this.a=d
this.b=e},
l8l:function l8l(d,e){this.a=d
this.b=e},
la4:function la4(d,e){this.a=d
this.b=e},
lgg:function lgg(d,e){this.a=d
this.b=e},
lg4:function lg4(d,e){this.a=d
this.b=e},
lfG:function lfG(d){this.a=d},
lfw:function lfw(d,e){this.a=d
this.b=e},
lfH:function lfH(d,e,f){this.a=d
this.b=e
this.c=f},
leJ:function leJ(d){this.a=d},
ld7:function ld7(d,e){this.a=d
this.b=e},
lcI:function lcI(d,e){this.a=d
this.b=e},
lcf:function lcf(d,e,f){this.a=d
this.b=e
this.c=f},
lbA:function lbA(d,e){this.a=d
this.b=e},
laQ:function laQ(d,e){this.a=d
this.b=e},
lbB:function lbB(d,e){this.a=d
this.b=e},
laP:function laP(d,e){this.a=d
this.b=e},
lbC:function lbC(d,e){this.a=d
this.b=e},
laO:function laO(d,e){this.a=d
this.b=e},
lbD:function lbD(d,e){this.a=d
this.b=e},
laN:function laN(d,e){this.a=d
this.b=e},
ld6:function ld6(d,e){this.a=d
this.b=e},
lcJ:function lcJ(d,e){this.a=d
this.b=e},
lcK:function lcK(d,e,f){this.a=d
this.b=e
this.c=f},
lcg:function lcg(d){this.a=d},
m3O:function m3O(d){this.a=d},
clV:function clV(d,e){this.a=d
this.b=e},
bra:function bra(d,e){this.b=d
this.a=e},
mbT:function mbT(d){this.a=d},
mbR:function mbR(d,e){this.a=d
this.b=e},
mbn:function mbn(d,e){this.a=d
this.b=e},
mbU:function mbU(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mbl:function mbl(d,e){this.a=d
this.b=e},
mbm:function mbm(d){this.a=d},
lxZ:function lxZ(d){this.a=d},
lxI:function lxI(d,e,f){this.a=d
this.b=e
this.c=f},
lxr:function lxr(d,e,f){this.a=d
this.b=e
this.c=f},
lrx:function lrx(d){this.a=d},
lry:function lry(d,e){this.a=d
this.b=e},
lrz:function lrz(d){this.a=d},
lqS:function lqS(d,e){this.a=d
this.b=e},
lqR:function lqR(d){this.a=d},
lt4:function lt4(d){this.a=d},
lsv:function lsv(d,e){this.a=d
this.b=e},
lsu:function lsu(d,e){this.a=d
this.b=e},
lsj:function lsj(d,e){this.a=d
this.b=e},
lte:function lte(d){this.a=d},
lxk:function lxk(d){this.a=d},
lwY:function lwY(d){this.a=d},
lwZ:function lwZ(d){this.a=d},
lwA:function lwA(){},
lw5:function lw5(d){this.a=d},
ltU:function ltU(d,e){this.a=d
this.b=e},
lw6:function lw6(d){this.a=d},
ltS:function ltS(d,e){this.a=d
this.b=e},
lw7:function lw7(d){this.a=d},
ltR:function ltR(d,e){this.a=d
this.b=e},
lw8:function lw8(d){this.a=d},
ltQ:function ltQ(d,e){this.a=d
this.b=e},
lw9:function lw9(d){this.a=d},
lwa:function lwa(d){this.a=d},
ltP:function ltP(d,e){this.a=d
this.b=e},
lwc:function lwc(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aU2:function aU2(d,e){this.c=d
this.a=e},
c0z:function c0z(){this.d=$
this.c=this.a=null},
iNe:function iNe(d){this.a=d},
iMP:function iMP(d){this.a=d},
iMk:function iMk(d,e){this.a=d
this.b=e},
iMQ:function iMQ(d){this.a=d},
iMj:function iMj(d,e){this.a=d
this.b=e},
iMR:function iMR(d){this.a=d},
iMi:function iMi(d,e){this.a=d
this.b=e},
lNX:function lNX(d){this.a=d},
lMU:function lMU(d){this.a=d},
lM_:function lM_(){},
lM0:function lM0(d){this.a=d},
lM1:function lM1(d){this.a=d},
lM2:function lM2(d,e){this.a=d
this.b=e},
lM3:function lM3(d,e){this.a=d
this.b=e},
lNl:function lNl(){},
lF_:function lF_(d){this.a=d},
lF0:function lF0(){},
lFT:function lFT(d,e){this.a=d
this.b=e},
lH2:function lH2(d){this.a=d},
lHw:function lHw(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lI7:function lI7(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lHW:function lHW(d){this.a=d},
lHG:function lHG(d){this.a=d},
lHY:function lHY(d){this.a=d},
lHz:function lHz(d){this.a=d},
lHX:function lHX(d){this.a=d},
lHE:function lHE(d,e,f){this.a=d
this.b=e
this.c=f},
lHF:function lHF(d){this.a=d},
lGx:function lGx(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lH3:function lH3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lH4:function lH4(d){this.a=d},
lH5:function lH5(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lK4:function lK4(d,e){this.a=d
this.b=e},
lJQ:function lJQ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lFr:function lFr(d,e){this.a=d
this.b=e},
lFq:function lFq(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dFo:function dFo(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jeL:function jeL(){},
dB8:function dB8(d,e,f){this.c=d
this.d=e
this.a=f},
j7A:function j7A(d,e){this.a=d
this.b=e},
brt:function brt(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_N:function m_N(){},
m_s:function m_s(d){this.a=d},
lZU:function lZU(d){this.a=d},
lZW:function lZW(d){this.a=d},
lZX:function lZX(d){this.a=d},
m0q:function m0q(d,e){this.a=d
this.b=e},
lZ3:function lZ3(d){this.a=d},
lYs:function lYs(d){this.a=d},
lYv:function lYv(d){this.a=d},
lYt:function lYt(d){this.a=d},
lYu:function lYu(d){this.a=d},
lXO:function lXO(d){this.a=d},
m0N:function m0N(d){this.a=d},
bRs:function bRs(d,e){this.c=d
this.a=e},
edV:function edV(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kOd:function kOd(d){this.a=d},
kOe:function kOe(d){this.a=d},
kOf:function kOf(d){this.a=d},
kOb:function kOb(d){this.a=d},
kOc:function kOc(d){this.a=d},
kOa:function kOa(d,e){this.a=d
this.b=e},
kO9:function kO9(d){this.a=d},
kO8:function kO8(d){this.a=d},
mcB:function mcB(d){this.a=d},
cmr:function cmr(d,e){this.c=d
this.a=e},
atP(d,e,f,g,h){return new D.Ob(d,h,e,g,f,null)},
nbw(d,e,f,g,h,i,j){return new D.Su(g,i,j,d,h,!0,e,null,null,f,null)}},L,D,N,A6,Az,AA,AB,E,Q,AC,M,AD,S,Y,AE,A7,H,AF,AG,A8,AH,AI,T,A9,AJ,AK,Aa,Z,AL,AM,AN,AO,Ab,Ac,O,Ad,AP,U,R,AQ,AR,AS,AT,AU,Ae,AV,Af,AW,Ag,AX,K,F,AY,I,AZ,B_,B0,B1,Ah,B2,B3,B4,B5,B6,Ai,B7,B8,B9,Ba,Bb,Bc,Bd,Be,A_,A0,Bf,Bg,Bh,Bi,Bj,W,X
J=c[1]
B=c[0]
C=c[2]
Aj=c[1050]
A1=c[789]
Ak=c[1052]
Al=c[1055]
A2=c[371]
G=c[361]
P=c[614]
Am=c[1070]
A3=c[1063]
A4=c[1062]
An=c[1114]
Ao=c[1069]
Ap=c[1060]
Aq=c[1075]
Ar=c[1076]
As=c[408]
At=c[358]
Au=c[1001]
Av=c[181]
Aw=c[1077]
V=c[360]
A5=c[456]
Ax=c[1025]
Ay=c[738]
A=a.updateHolder(c[41],A)
L=c[1112]
D=c[68]
N=c[755]
A6=c[1113]
Az=c[1097]
AA=c[911]
AB=c[354]
E=c[245]
Q=c[240]
AC=c[185]
M=c[989]
AD=c[234]
S=c[192]
Y=c[279]
AE=c[221]
A7=c[330]
H=c[986]
AF=c[517]
AG=c[651]
A8=c[352]
AH=c[600]
AI=c[505]
T=c[220]
A9=c[992]
AJ=c[284]
AK=c[355]
Aa=c[178]
Z=c[210]
AL=c[1021]
AM=c[692]
AN=c[1018]
AO=c[1019]
Ab=c[1020]
Ac=c[1003]
O=c[347]
Ad=c[1015]
AP=c[749]
U=c[329]
R=c[372]
AQ=c[384]
AR=c[1017]
AS=c[995]
AT=c[994]
AU=c[996]
Ae=c[254]
AV=c[1012]
Af=c[894]
AW=c[624]
Ag=c[308]
AX=c[460]
K=c[364]
F=c[359]
AY=c[209]
I=c[381]
AZ=c[275]
B_=c[236]
B0=c[228]
B1=c[1016]
Ah=c[201]
B2=c[335]
B3=c[1006]
B4=c[513]
B5=c[319]
B6=c[162]
Ai=c[1030]
B7=c[1022]
B8=c[1023]
B9=c[499]
Ba=c[179]
Bb=c[339]
Bc=c[471]
Bd=c[1028]
Be=c[637]
A_=c[1038]
A0=c[1039]
Bf=c[1040]
Bg=c[218]
Bh=c[163]
Bi=c[173]
Bj=c[1000]
W=c[311]
X=c[383]
A.cY2.prototype={
seJ(d){var x=this
if(d.i(0,x.bW))return
x.bW=d
x.cJ=new A.bra(d,null)
x.bJ()},
sfj(d){if(d===this.bP)return
this.bP=d
this.bJ()},
sv2(d){if(d.i(0,this.cf))return
this.cf=d
this.bJ()},
aU(d){this.cJ=new A.bra(this.bW,null)
this.bst(d)},
aw(){this.cJ=null
this.bsu()},
m(){this.cJ=null
this.kF()},
J(d,e){var x,w=this,v=w.A$
if(v==null||!v.dy.w)return
x=new A.hbl(w,d,e,w.bm2())
switch(w.bP.a){case 0:x.$0()
v=w.A$
v.toString
d.f_(v,e)
break
case 1:d.f_(v,e)
x.$0()
break}}}
A.cYg.prototype={
gmB(){var x=this.A$
if(x!=null)return x.gmB()
return F.iO.prototype.gmB.call(this)},
eR(d){if(!(d.b instanceof F.F9))d.b=new F.F9(C.J)},
bB(){var x=this,w=x.A$
w.toString
w.bo(y.cN.a(B.O.prototype.ga6.call(x)),!0)
x.dy=x.A$.dy},
J(d,e){var x=this.A$
if(x!=null)d.f_(x,e)},
Jn(d,e,f){var x=this.A$
return x!=null&&x.dy.r>0&&x.af0(d,e,f)},
iN(d,e){var x=d.b
x.toString
y.v.a(x).a_p(e)}}
A.cdz.prototype={
aU(d){var x
this.dM(d)
x=this.A$
if(x!=null)x.aU(d)},
aw(){this.dN()
var x=this.A$
if(x!=null)x.aw()}}
A.cE0.prototype={
aK(d){var x=new A.cY2(this.e,C.S,B.Qs(d,null),null,B.aT())
x.aI()
x.sbp(null)
return x},
b_(d,e){e.seJ(this.e)
e.sfj(C.S)
e.sv2(B.Qs(d,null))}}
A.c_O.prototype={
p(){return new A.c03()}}
A.c03.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.b,w)
v=this.d=new F.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.c,w)
v=this.e=new F.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
ciG(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return D.atU(C.aC,Ap.xd,v,N.FQ,B.d(new E.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=D.bH(u)
if(x==null)x=$.bF()
u=w.a
return new Q.qK(u.c.a.c,u.d,new A.iEx(x),new A.iEy(w),M.lu,v)},
b63(){return new AY.t8(new A.iF7(this),new A.iF9(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bw(new A.iKc(this,d),null,this.a.c.a.c,null)}}
A.bYj.prototype={
h(d){var x,w=this,v=null,u=B.d(w.d,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gS()
t=(t==null?C.w:t).Z(1)>=1.6?B.d(w.c.fO(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gS()
x=(x==null?C.w:x).Z(1)>=1.6?v:B.d(w.c.fO(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return D.zv(!1,v,new A.iis(w,d),!1,v,v,t,u,v,x)}}
A.clV.prototype={
wi(d){return new A.bra(this,null)},
i(d,e){if(e==null)return!1
return e instanceof A.clV&&e.a.i(0,this.a)&&e.b===this.b},
ga7(d){return B.aH(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.bra.prototype={
my(d,e,f){var x=f.e,w=e.a,v=e.b,u=this.b
return D.ya(d,new B.y(w,v,w+x.a,v+x.b),u.a,C.ae,N.kC,u.b,C.U,1)}}
A.aU2.prototype={
p(){return new A.c0z()}}
A.c0z.prototype={
gc0(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=Q.uj(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc0()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bw(new A.iNe(this),null,this.gc0(),null)}}
A.dFo.prototype={
h(a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=D.bH(a4)
if(a3==null)a3=$.bF()
x=a3.a
w=$.dn()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.jeL())
s=t<=0?60:C.i.a1(O.Tu(1,!0,t/60,0,0,2).d*60)
r=D.bH(a4)
r=D.iU(x,(r==null?$.bF():r).d.a.d)
q=this.c
p=a3.b.r
o=B.d(q.aX(s),a2,a2,a2,a2,a2,a2,a2,a2,a2,p.u(x.dx),a2,a2,a2,a2,a2)
n=y.p
m=B.a([],n)
for(u=G.a_(u,0,y.bL),l=J.P(u.a),u=u.b,k=new G.a0(l,u),j=y.O,i=this.e;k.B();){h=k.c
h=h>=0?new B.v(u+h,l.gF()):B.M(B.Z())
g=h.a
f=h.b
h=B.U(B.an(v),B.aw(v),B.aG(v)+g,0,0,0,0)
h=q.gcr()[B.b5(h)-1]
e=q.aX(f)
d=""+g
a0=B.U(B.an(v),B.aw(v),B.aG(v)+g,0,0,0,0)
a0=a0.a===w.a&&a0.b===w.b&&a0.c===w.c
if(i){a1=B.U(B.an(v),B.aw(v),B.aG(v)+g,0,0,0,0)
a1=(q.a===H.ao?H.cd[B.b5(a1)-1]:q.gcr()[B.b5(a1)-1])[0]}else{a1=B.U(B.an(v),B.aw(v),B.aG(v)+g,0,0,0,0)
a1=q.a===H.ao?H.cd[B.b5(a1)-1]:q.gcr()[B.b5(a1)-1]}d=B.h(B.a([new F.bn(1,C.a8,new A.dB8(f/s,a0,new G.ax("today-day-slot-"+d,j)),a2),new B.N(a1,a2,p,a2,a2,a2,a2,a2,a2,a2,1,a2,a2,a2,a2,a2,new G.ax("today-day-label-"+d,j))],n),C.h,a2,C.b,C.j,4,C.c)
m.push(new F.bn(1,C.a8,new B.di(new B.fZ(a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,h+", "+e,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2,a2,a2,a2),!1,!1,a2,!0,!1,d,a2),a2))}return new D.fL(r,new B.n(A1.ni,B.h(B.a([o,F.R(new B.ad(new B.ai(a2,a2,new B.c7(new B.at(x.x,1,C.O,-1),C.p,C.p,C.p),a2,a2,a2,a2,C.V),C.S,F.C(m,C.k,a2,C.b,C.j,0,a2,a2),A_.AJ),1)],n),C.k,a2,C.b,C.j,3,C.c),a2),M.iO)}}
A.dB8.prototype={
h(d){var x=D.bH(d)
return new G.a5(new A.j7A(this,(x==null?$.bF():x).a),null)}}
A.brt.prototype={
gfi(){var x=this.d
return x===$?this.d=AC.zK(new A.m_N()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.R()},
cG(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cG=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghU())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(D.n1D(new A.m_s(r),p,y.y),$async$cG)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jz()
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
case 5:case 1:return B.ap(v,w)
case 2:return B.ao(t.at(-1),w)}})
return B.aq($async$cG,w)},
bv(d){return this.bmr(d)},
bmr(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cG(),$async$bv)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fh(null)
x=6
return B.ae($.aE.gpl(),$async$bv)
case 6:case 5:if(u.c!=null)u.a.c.fe(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bv,w)},
dt(d){return this.cH3(d)},
cH3(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cG(),$async$dt)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fh(d)
return B.ap(null,w)}})
return B.aq($async$dt,w)},
hl(){var x,w=this,v=null,u=w.a.c
if(u.f){u=u.as
u=(u==null?v:u.ghU())===!0&&w.a.c.jz()}else u=!1
if(u){AE.wr()
u=w.gfi()
x=w.c
x.toString
u=$.aE.CW$.x.v(0,u.c)
if(u==null)u=x
D.n1H(u,B.d(new E.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v,v)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fe(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i6(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new E.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.M)
for(v=0;v<4;++v){u=H.bJ[v]
t=new E.e(q.a.c.b.b)
s=u.a
w.push(new D.atI(new B.N([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new A.m0q(q,u),new B.c4(A3.rr[s],p,p,p,p,p,p,p,p,p,p,p,p,p),p))}t=B.d(new E.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cKm(B.b6(P.fH,p,p,p,p,p,p,p,p,p,p,p,p,p),t,A.nQH(q),p))
t=B.d(new E.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cKm(B.b6(AR.ox,p,p,p,p,p,p,p,p,p,p,p,p,p),t,q.giq(),p))
t=q.a.c
if(t.as!=null){t=B.d(new E.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=q.c
s.toString
r=S.et()
w.push(D.cKm(p,t,q.gia(),Y.ie(s,new B.cH(C.cT,!S.et(),!1,!1,r,C.aO),!0)))}D.o4Q(x,w,o)},
giC(){var x,w=new E.e(this.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=S.et()
return D.Gu(L.dDA,null,this.gkT(),null,w+"  "+Y.ie(v,new B.cH(C.f9,!S.et(),!1,!1,x,C.aO),!0))},
jS(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new E.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new E.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=D.atU(B.a([D.kN(B.d(O.T(v).ghR(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.gdU())],y.p),t,x,N.a9l,w)
s=w
break
case 0:s=new E.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(L.ekC)
s=B.J(t,t,t,D.Gw(x,t,t,t),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bw(new A.lZ3(this),null,this.a.c,null)},
aGx(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.kz(7,g)
for(x=0;x<7;++x)f[x]=B.U(B.an(d),B.aw(d),B.aG(d)+x,0,0,0,0)
w=m.a.c.hq(d)
v=y.s
u=B.a([],v)
for(t=0;t<7;++t){s=f[t]
r=m.a.c.b.b
u.push(r===H.ao?H.cd[B.b5(s)-1]:new E.e(r).gcr()[B.b5(s)-1])}r=new E.e(m.a.c.b.b).j(k,j,i,h)
q=B.a([],y.cw)
for(t=0;t<7;++t)q.push(w[t]/60)
p=m.c
p.toString
p=D.bH(p)
o=B.a([new D.D8(r,q,(p==null?$.bF():p).a.cy)],y.F)
v=B.a([],v)
for(g=G.a_(f,0,g),r=J.P(g.a),g=g.b,q=new G.a0(r,g);q.B();){p=q.c
p=p>=0?new B.v(g+p,r.gF()):B.M(B.Z())
n=m.a.c.b.b
v.push(new E.e(n).gcr()[B.b5(p.b)-1]+" "+new E.e(n).aX(w[p.a]))}g=m.c
g.toString
g=B.S(g,C.z)
g=g==null?l:g.gS()
g=C.i.G((g==null?C.w:g).Z(12)/12,1,1.6)
r=m.a.c.b.b
q=new E.e(r).j(k,j,i,h)
r=C.d.aC(v,new E.e(r).j(", ","\u060c ","\u3001",", "))
return B.J(l,l,l,new B.a6(!0,D.nzi(155*g,u,new E.e(m.a.c.b.b).j(k,j,i,h),o,new At.r9("","",l,new A.m0N(m))),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,q,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,r)}}
A.bRs.prototype={
p(){return new A.edV(new B.al(null,y.bq))}}
A.edV.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=Q.uz(x,v.a.c,$.oav())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bw(new A.kOd(this),null,this.gfz().b,null)}}
A.cmr.prototype={
p(){var x=null,w=y.z
return new A.brt(new F.cD(I.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","A(ha)","YN(c)","a5()","eI(c,D)","fg(c)","~()","bX<~>()","atT()","kb<l>(c,D)","YQ<~>(b(c))","Ob(c)","atN(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","M0(c)","~(en)","yq(c,D)","b8(c,cD,~()?)","a4k(c,~(),A)","Od(c)","~(el)","~(ek)","hv(c,D)","hv(c)","ka<a8?>(c,b?)","a5(c,b?)","aU2(c)","~(eS)","~(ef)","ho(c,b?)","Od(c,iF<aX>)","b(Od)","v0(c,jS)","~(bV)","atY(c,e0)","Ev(c,bV,Y<V>)","D7(c,Y<V>,b?)","l(r,ff)","a4o(b)","b(c,dU,hL)","b(c,hH)","l(r,l,ff)","atG(c,b?)","BP(dC)","~(Gv)"])
A.hbl.prototype={
$0(){var x,w,v,u=this,t=u.a,s=t.cJ
s.toString
x=u.d
w=x.a
v=x.b
return s.my(u.b.geg(),u.c.au(0,new B.p(w,v)),t.cf.Mx(new B.E(x.c-w,x.d-v)))},
$S:0}
A.iEx.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.e,C.a1,x,x,x,x)},
$S:59}
A.iEy.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.aW(t[5],u)
x=t[2]
w=x==="maya"?K.cf:K.f_
x=v.cX(x)
v=t[0]
return D.okz(null,e.c,x,w,t[3],u,v)},
$S:z+12}
A.iF7.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iF9.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(D.bFf(e,!0,x,x,x,x,x,x,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,x,x,x,!1,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x),1),D.Gu(Ax.qc,x,f,x,new E.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+16}
A.iKc.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bw(new A.iJQ(x,v,this.b),null,v,null)},
$S:12}
A.iJQ.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jG(a6.b.a),a8=a5.a.c.a.c.x===H.h8,a9=B.a2(this.c,C.aa,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.jl(new E.e(a5.a.c.a.c.b.b)):C.dE,b2=a5.a,b3=b2.c,b4=D.b4v(C.aC,a5.giw(),B.d(new E.e(b3.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h))
if(a8){b3=a9?h:a5.b63()
x=b3
b3=b2
b2=x}else{b2=b3.c
b2.toString
b3=S.et()
b3=Y.ie(b2,new B.cH(C.cT,!S.et(),!1,!1,b3,C.aO),!0)
b2=a6.ghU()?a5.a.c.gia():h
w=a5.a
b3=D.nbA(D.O5(!1,B.d(new E.e(w.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),L.dD7,h,b2),b3)
b2=b3
b3=w}b3=b3.c.a.c
w=b3.x
b3=b3.b.b
v=y.p
b3=B.a([D.nby(new A.iGo(a5),w.a,B.a([B.d(new E.e(b3).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new E.e(b3).pJ(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.ciG()],v)
if(a9)a6.push(a5.b63())
C.d.D(b3,a6)}else{w=D.frQ(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,N.L2)
u=new E.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=D.bFf(a5.ged(),!0,h,b1.v(0,"title"),h,h,h,h,h,h,h,u,1,h,new A.iGp(a5,a6),h,h,!1,h,h,h)
t=new E.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=D.nbz(a5.giQ(),h,h,t,7,3,new A.iGr(a5,a6))
s=new E.e(a5.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=D.nzn($.dn(),b1.v(0,"due"),r,s,q,a6.gqG(),b0.f)
s=D.atL(new E.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),!0)
r=C.q.G(b0.r,5,480)
p=a5.a.c.a.c.b.b
r=B.a([s,new B.a7(C.F,h,h,D.nzx(new E.e(p).ga2k(),480,5,new A.iGs(a6,b0),new E.e(p).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),5,r),h)],v)
o=b1.v(0,"estimate")
if(o!=null)r.push(D.bEv(h,o,h,h))
s=B.h(r,C.k,h,C.b,C.j,4,C.c)
r=a5.a.c.a.c.b.b
p=D.atL(new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1),!0)
r=new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.P)
for(m=y.C,l=0;l<3;++l){k=M.j5[l]
j=new E.e(a5.a.c.a.c.b.b)
n.push(new D.Ex(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=B.h(B.a([p,D.nbv(!0,new A.iGt(a6,b0),n,b0.w,r,y.W)],v),C.k,h,C.b,C.j,6,C.c)
p=D.atL(new E.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),!0)
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=H.hR[l]
j=new E.e(a5.a.c.a.c.b.b)
n.push(new D.a4e(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iGu(a6,i),h))}p=B.h(B.a([p,Ag.i3(n,I.av,8,8)],v),C.v,h,C.b,C.j,6,C.c)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([D.zv(!1,h,h,!1,h,h,h,B.d(new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),D.nzj(new A.iGv(a6,b0),new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),D.zv(!1,h,h,!1,h,h,h,B.d(new E.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),D.nzz(new A.iGw(a6,b0),new E.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.bYj(new E.e(m),new E.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new A.iGx(a6),h))}C.d.D(b3,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a5(new A.iGy(a5,b0,b1,a6),h),q,s,r,p,D.Gw(n,0,h,h)],v))}return F.pL(!1,A.atP(B.h(b3,C.k,h,C.b,C.j,18,C.c),b2,!1,!0,b4),new A.iGz(a5),y.X)},
$S:z+23}
A.iGz.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iGo.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=Bd.lo[d]
x.W()
return null},
$S:2}
A.iGp.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGr.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGy.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=B.a2(d,C.aa,y.w).w,k=e.b
if(k>=600){x=B.S(d,C.z)
x=x==null?m:x.gS()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
if(!(l.a.a<600))k=w?(k-16)/2:C.i.G(k,0,320)
l=n.a
x=new E.e(l.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
v=n.b
u=y.s
t=B.a([],u)
for(s=0;s<3;++s)t.push(H.bh[s].a)
r=n.c
q=n.d
p=y.N
t=D.nbr(l.a.c.a.c.gkX(),r.v(0,"project"),m,x,new A.iFJ(q,v),t,!0,v.d,p)
x=l.a.c.a.c.b.b
o=new E.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=new E.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(H.bS[s].a)
return F.bc(I.L,B.a([new B.u(k,m,t,m),new B.u(k,m,D.nbr(l.a.c.a.c.gkU(),r.v(0,"assignee"),x,o,new A.iFK(q,v),u,!0,v.e,p),m)],y.p),I.av,C.y,I.L,16,16,m)},
$S:z+4}
A.iFJ.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFK.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iGs.prototype={
$1(d){var x=this.a
x.b=this.b.oz(d)
x.W()
return null},
$S:2}
A.iGt.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+14}
A.iGu.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iGv.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:23}
A.iGw.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iGx.prototype={
$1(d){var x=this.a
x.b=x.b.oE(d)
x.W()
return null},
$S:2}
A.iis.prototype={
$0(){return this.blw()},
blw(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new D.Gv(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(D.exo(new A.ii5(t,s),r,null,B.d(s.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),y.D),$async$$0)
case 2:u=e
if(u!=null&&r.e!=null)s.f.$1(u.a*60+u.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.ii5.prototype={
$1(d){return new Ae.fg(new A.ihY(this.a,this.b),null)},
$S:z+5}
A.ihY.prototype={
$2(d,e){var x=null,w=this.a,v=this.b
return B.h(B.a([D.nzD(1,new A.ihI(w,e),v.d,w.a),D.O5(!1,B.d(v.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.ihJ(w,d))],y.p),C.h,x,C.b,C.f,16,C.c)},
$S:126}
A.ihI.prototype={
$1(d){return this.b.$1(new A.ihH(this.a,d))},
$S:z+43}
A.ihH.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ihJ.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.kfN.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.llM.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iT()},
$S:96}
A.llL.prototype={
$1(d){return A.nky(new A.llA(this.a))},
$S:106}
A.llA.prototype={
$1(d){var x=this.a
return new B.bw(new A.lll(x),null,x.a.c,null)},
$S:137}
A.lll.prototype={
$2(d,e){return new G.a5(new A.ll6(this.a),null)},
$S:z+24}
A.ll6.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return T.vY(new A.lki(w,x),new A.lkk(),new A.lkl(w),new A.lkm(w,x),462,new A.lkn(w),v,null,y.N)},
$S:z+9}
A.lkn.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.lkm.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oAj(x),this.b)},
$S:7}
A.lkk.prototype={
$1(d){return D.nbt(d,null,y.H)},
$S:z+10}
A.lki.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.ljH(e,x),null),this.b)},
$S:89}
A.ljH.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_O(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.lkl.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=D.b4v(C.aC,w,B.d(new E.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===M.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new E.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.atP(A.oGj(AZ.oY(D.atU(C.aC,Aj.Lf,B.d(new E.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),N.FQ,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.lf2.prototype={
$0(){return A.nQ6(this.a)},
$S:0}
A.lgv.prototype={
$1(d){return d.lm()},
$S:z+0}
A.liM.prototype={
$1(d){var x=this.a.a.c
new A.lhj(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhj.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.liN.prototype={
$1(d){var x,w=null,v=this.a,u=A.ozJ(v),t=this.b,s=t.gj_(),r=v.a
if(s===0)t=new E.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new E.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(s).dI(t.gj_())+")"}u=D.kN(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),L.dCY,!1,w,u)
t=v.a.c
s=t.e
t=t.b.b
x=[u,D.kN(B.d(s?new E.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,!1,w,new A.lhi(v))]
return Aa.tr(C.d.gai(x),w,w,6,C.d.gb5(x),8)},
$S:z+13}
A.lhi.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.liO.prototype={
$1(d){var x=this.a.a.c
new A.lhh().$1(x.c)
x.W()
return null},
$S:3}
A.lhh.prototype={
$1(d){return d.a=M.fm},
$S:z+0}
A.liP.prototype={
$1(d){var x=this.a.a.c
new A.lhg(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lhg.prototype={
$1(d){return d.d=d.d.dW(B.cu([this.a],y.X))},
$S:z+0}
A.liQ.prototype={
$1(d){var x=this.a.a.c
new A.lhe(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lhe.prototype={
$1(d){return d.e=d.e.dW(B.cu([this.a],y.X))},
$S:z+0}
A.liR.prototype={
$0(){return this.a},
$S:z+8}
A.liT.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=(e.b-1080)/2,n=q.a
if(o>n)n=o
x=q.b
w=x.c
w.toString
w=Ba.LP(w)
v=B.aL(q.d,y.l)
u=q.e
t=u.length
if(t===0)v.push(q.f)
else v.push(D.b4o(B.d(new E.e(x.a.c.b.b).oj(t),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)))
v=B.h(v,C.k,p,C.b,C.j,12,C.c)
t=q.r
s=x.c
s.toString
s=B.S(s,C.jk)
s=s==null?p:s.as
r=y.p
return B5.t9(0,p,C.m,p,C.u,p,I.h6,p,p,p,!1,p,C.x,!1,B.a([new F.Cm(new B.K(n,24,n,32+w+q.c.r.d),new B6.M_(B.a([new Bg.oc(v,p),new A.cE0(new A.clV(t,s===!0),Bh.Jk(new A.lhd(u,q.w,t,x),u.length,p),p)],r),p),p)],r))},
$S:z+15}
A.lhd.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a,r=s[e],q=e===0?u.b:C.as
q=AD.BA(e===s.length-1?u.b:C.as,q)
x=u.c.d
w=B.dl(t,t,x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,!0,t,t,t,t,t,t,t,t)
v=B.a([],y.p)
if(e>0)v.push(L.cCa)
v.push(A.oz6(u.d,s[e]))
return new B.fV(q,t,C.au,B.bs(F.bo(B.h(v,C.k,t,C.b,C.f,0,C.c),t,t,t,t,w,t,t,t),new B.bb(t,t,t,t,t,x,t,t,t)),new G.ax("task-well-row-"+r.a,y.O))},
$S:1248}
A.l9q.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l9r.prototype={
$0(){var x=this.a,w=this.b
return A.bpZ(x,w,new A.l94(x,w,this.c))},
$S:0}
A.l94.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.l9s.prototype={
$0(){return A.nPV(this.a,this.b)},
$S:0}
A.l8g.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.l8i.prototype={
$1(d){return d.y},
$S:z+1}
A.l8j.prototype={
$0(){var x=this.a,w=this.b
return A.bpZ(x,w,new A.l80(x,w,this.c))},
$S:0}
A.l80.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.l8k.prototype={
$0(){return A.ejt(this.a,this.b)},
$S:0}
A.l8l.prototype={
$0(){return A.nPV(this.a,this.b)},
$S:0}
A.la4.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.Gu(L.dCQ,null,e,null,w+(x===H.ao?"\u060c ":" \xb7 ")+this.b)},
$S:z+17}
A.lgg.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oH(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
D.n1H(u,B.d(new E.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new E.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lg4(w,v))},
$S:0}
A.lg4.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.lfG.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bh[w]
t.push(new D.D7(new B.N(E.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,u,u,new A.lfw(d,v),!1,u,!1,u,u))}return D.Gw(t,u,u,u)},
$S:z+18}
A.lfw.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lfH.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.leJ.prototype={
$0(){return A.laB(this.a)},
$S:9}
A.ld7.prototype={
$1(d){return new Ae.fg(new A.lcI(this.a,this.b),null)},
$S:z+5}
A.lcI.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lcf(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.j,12,C.c)},
$S:126}
A.lcf.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gS()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new E.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.j)
for(q=y._,p=0;p<3;++p){o=M.iX[p]
n=new E.e(x.a.c.b.b)
r.push(new D.rz(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=D.b4q(r,u,new A.lbA(t,q),s,y.A)
u=new E.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Y)
for(m=y.f,p=0;p<3;++p){o=M.j0[p]
l=new E.e(x.a.c.b.b)
n.push(new D.rz(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=D.b4q(n,u,new A.lbB(t,q),r,y.B)
r=new E.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=D.nbq(j,j,l.gkX(),r,new A.lbC(t,q),m,j,t.c,k)
l=new E.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bS[p].a)
return F.bc(I.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,D.nbq(j,j,x.a.c.gkU(),l,new A.lbD(t,q),n,j,t.d,k),j)],y.p),I.av,C.y,I.L,16,24,j)},
$S:z+4}
A.lbA.prototype={
$1(d){return this.b.$1(new A.laQ(this.a,d))},
$S:z+19}
A.laQ.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lbB.prototype={
$1(d){return this.b.$1(new A.laP(this.a,d))},
$S:z+20}
A.laP.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lbC.prototype={
$1(d){return this.b.$1(new A.laO(this.a,d))},
$S:17}
A.laO.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lbD.prototype={
$1(d){return this.b.$1(new A.laN(this.a,d))},
$S:17}
A.laN.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ld6.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.Ms(new E.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.lcJ(x,d)),new B.Ms(new E.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.lcK(this.a,x,d))],y.L)},
$S:495}
A.lcJ.prototype={
$0(){A.nQ6(this.a)
this.b.$0()},
$S:0}
A.lcK.prototype={
$0(){var x=this.b.a.c
new A.lcg(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lcg.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m3O.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+21}
A.mbT.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+22}
A.mbR.prototype={
$1(d){var x,w,v,u=null,t=this.a.$1(new A.mbn(d,this.b)),s=B.a([],y.p),r=J.cw(t)
if(r.gf9(t)){x=r.gb5(t).b
s.push(D.O5(!1,B.d(r.gb5(t).a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,x))}for(r=r.gC5(t),r=B.fm(r,1,u,r.$ti.l("cs.E")),x=r.$ti,r=new B.dg(r,r.gaf(0),x.l("dg<cs.E>")),x=x.l("cs.E");r.B();){w=r.d
if(w==null)w=x.a(w)
v=w.b
s.push(new D.Gs(new B.N(w.a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),v,u,!1,u,!1,N.a9j,u))}return B.h(s,C.k,u,C.b,C.f,8,C.c)},
$S:182}
A.mbn.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbU.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.mbl(d,r.e))
if(o==null)o=Am.Xf
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=F.a3(r.c.$1(d),C.m,q,C.u,q,q,q,q,q,q,!1,C.x)
w=B.a([],y.K)
for(v=J.iI(o),u=v.gC5(o),u=B.fm(u,1,q,u.$ti.l("cs.E")),t=u.$ti,u=new B.dg(u,u.gaf(0),t.l("dg<cs.E>")),t=t.l("cs.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.Eu(new B.N(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.Eu(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.mbm(d),!1,!1))
if(v.gf9(o))w.push(new D.Eu(B.d(v.gb5(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb5(o).b,!0,!1))
return D.cKq(w,x,p)},
$S:z+2}
A.mbl.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbm.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lxZ.prototype={
$1(d){var x=this.a.a.c
x.w=A9.eM[d]
x.W()
return null},
$S:2}
A.lxI.prototype={
$0(){return new G.a5(new A.lxr(this.a,this.b,this.c),null)},
$S:z+3}
A.lxr.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.C(B.a([F.R(j,1),new B.u(280,o,A.nQy(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.nQy(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=D.bH(n)
x=(n==null?$.bF():n).b
n=i.a.c
w=n.jc(n.Q)
n=i.a.c
v=n.b.e
u=B0.vd(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gS()
t=(n==null?C.w:n).Z(1)
n=i.a.c.b.b
j=new E.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new E.e(n).gn4()
r=D.nzq(o,j,o,u.b,o,new E.e(n).ps(w,v),160*C.i.G(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new E.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),o,o,o,o,o,o,o,o,o,x.e,o,o,o,o,o),B.d(new E.e(s).aX(v),o,o,o,o,o,o,o,o,o,x.c,o,o,o,o,o),B.d(new E.e(i.a.c.b.b).oV(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.Q(r,o,o),q],l))
else s.push(F.C(B.a([r,F.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(i.aGx(i.a.c.Q))
n=A.nQH(i)
s.push(D.O5(!1,B.d(new E.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),Ad.aCL,o,n))
s=D.cKk(B.h(s,C.k,o,C.b,C.j,12,C.c),o,AA.pb,o)
i=A.oAV(i,m)
n=m?F.C(B.a([F.R(s,2),F.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.ox0(i)
if(n==null){n=B.a([new Z.hI(A.nOv(i),150,8,o),A.nOa(i)],l)
if(p!=null)n.push(p)
n.push(A.nNR(i,220))}else{j=B.aL(A.nOv(i),y.l)
if(p!=null)j.push(p)
n=B.a([new Z.hI(j,150,8,o),new Z.hI(B.a([A.nOa(i),A.nNR(i,Math.max(220,n*7/12-45))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.lrx.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lry.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=D.bH(p)
x=(p==null?$.bF():p).b.e
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=Ah.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new E.e(q.b.b).oZ(q.Q,!0)
return B.d(t<=e.b?p:C.A.k9(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:98}
A.lrz.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lqS.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lqR.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lt4.prototype={
$0(){return A.ls7(this.a)},
$S:9}
A.lsv.prototype={
$1(d){return new A.aU2(this.a.a.c,this.b)},
$S:z+25}
A.lsu.prototype={
$1(d){return B.a([new B.Ms(new E.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.lsj(this.b,d))],y.L)},
$S:496}
A.lsj.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc0())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lte.prototype={
$0(){return A.lwO(this.a)},
$S:9}
A.lxk.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.cKq(B.a([new D.Eu(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lwY(d),!1,!1),new D.Eu(B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lwZ(d),!0,!0)],y.K),x,v)},
$S:z+2}
A.lwY.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lwZ.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lwA.prototype={
$1(d){return new B.n(AM.f4,d,null)},
$S:25}
A.lw5.prototype={
$1(d){var x=this.a
new A.ltU(x,d).$0()
x.W()
return null},
$S:z+26}
A.ltU.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lw6.prototype={
$1(d){var x=this.a
new A.ltS(x,d).$0()
x.W()
return null},
$S:8}
A.ltS.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lw7.prototype={
$1(d){var x=this.a
new A.ltR(x,d).$0()
x.W()
return null},
$S:z+27}
A.ltR.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lw8.prototype={
$1(d){var x=this.a
new A.ltQ(x,d).$0()
x.W()
return null},
$S:3}
A.ltQ.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lw9.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+36}
A.lwa.prototype={
$1(d){var x=this.a
new A.ltP(x,d).$0()
x.W()
return null},
$S:8}
A.ltP.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.lwc.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?F.C(B.a([F.R(B.h(B.a([v,u,t],s),C.k,w,C.b,C.j,18,C.c),2),F.R(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.h(B.a([v,r,u,t],s),C.k,w,C.b,C.j,18,C.c)},
$S:47}
A.iNe.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new E.e(s),q=t.gc0(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:E.qM(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([D.nzo($.dn(),p.v(0,"start"),m,u,o,l,q.gpC(),n),D.Gw(B.a([new A.bYj(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iMP(t),u)],k),0,u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(D.bEv(u,x,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.g)
for(m=y.o,w=0;w<3;++w){v=H.bh[w]
n.push(new D.rz(v.a,new B.N(E.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(D.b4q(n,o,new A.iMQ(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(D.nbz(u,p.v(0,"note"),q,s,5,2,new A.iMR(t)))
return B.h(k,C.k,u,C.b,C.j,12,C.c)},
$S:85}
A.iMP.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMk(x,d).$0()
w.W()
return null},
$S:2}
A.iMk.prototype={
$0(){return this.a.gc0().c=this.b},
$S:0}
A.iMQ.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMj(x,d).$0()
w.W()
return null},
$S:1}
A.iMj.prototype={
$0(){return this.a.gc0().d=this.b},
$S:0}
A.iMR.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMi(x,d).$0()
w.W()
return null},
$S:1}
A.iMi.prototype={
$0(){return this.a.gc0().e=this.b},
$S:0}
A.lNX.prototype={
$0(){return new G.a5(new A.lMU(this.a),null)},
$S:z+3}
A.lMU.prototype={
$2(b8,b9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=null,b6=b9.b,b7=B.S(b8,C.z)
b7=b7==null?b5:b7.gS()
x=b6>=590*(b7==null?C.w:b7).Z(1)
b7=B.S(b8,C.z)
b7=b7==null?b5:b7.gS()
w=32*C.i.G((b7==null?C.w:b7).Z(1),1,1.25)
b7=B.S(b8,C.z)
b7=b7==null?b5:b7.gS()
v=(b7==null?C.w:b7).Z(1)
if(x)b6=(b6-24)/2
if(v>=1.5||b6/v<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c\xa0":"\xa0\xb7\xa0"
b7=this.a
t=b7.a.c.gnN()
s=new E.e(b7.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(D.zv(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.oD_(b7,t[o]))
p=b7.a.c.b.b
m=B.d(new E.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5)
p=n===0?b5:new E.e(p).nY(new B.aV(t,new A.lM_(),B.aN(t).l("aV<1>")).gaf(0),t.length)
p=p==null?b5:B.d(p,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5)
q.push(D.zv(!1,AT.TO,new A.lM0(b7),!1,b5,b5,p,m,b5,b5))
l=D.Gw(q,52,s,AS.il)
k=b7.a.c.gnZ()
s=new E.e(b7.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(k.length===0)q.push(D.zv(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=G.a_(k,0,y.a5),n=J.P(p.a),p=p.b,m=new G.a0(n,p),j=y.w,i=y.O,h=y.bw;m.B();){g=m.c
g=g>=0?new B.v(p+g,n.gF()):B.M(B.Z())
f=g.a
e=g.b
g=k.length
d=b7.c.q(h)
d=d==null?b5:d.w.c
a0=(d==null?$.bF():d).a
d=f>0?a0.x:C.E
g=f+1<g?a0.x:C.E
g=B.h(B.a([new F.bn(1,C.a8,new B.aA(d,!0,C.bv,b5),b5),new F.bn(1,C.a8,new B.aA(g,!0,C.bv,b5),b5)],r),C.h,b5,C.b,C.j,0,C.c)
d=D.op(a0,b5).adb(0.12,0)
a1=b7.a.c.b.b
a2=e.a
a3=E.aW(a2[3],a1)
a1=new E.e(a1).nM(e)
a4=b7.c
a4.toString
a4=B.a2(a4,C.z,j)
a4=a4==null?b5:a4.w
a4=a4==null?b5:a4.gS()
if((a4==null?C.w:a4).Z(1)>=1.5)a4="\n"
else a4=b7.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new B.ac(C.N,b5,C.a0,C.m,B.a([new B.dm(27,0,b5,0,2,b5,g,b5),new D.D7(new B.N(a3,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(a1+a4+b7.a.c.c4(a2[4]),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.u(13,13,new D.fL(d,b5,b5),new G.ax("today-blocks-lead-"+f,i)),b5,b5,b5,!1,b5,!1,b5,b5)],r),b5))}q.push(D.zv(!1,L.dE4,new A.lM1(b7),!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
a5=D.Gw(q,52,s,A0.ny)
a6=b7.a.c.gmJ()
s=new E.e(b7.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a6.length===0)q.push(D.zv(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=a6.length,o=0;o<a6.length;a6.length===p||(0,B.H)(a6),++o){a7=a6[o]
n=b7.a.c.b.b
m=E.aW(a7.b,n)
n=new E.e(n).gcr()[B.b5(a7.f)-1]
g=b7.c
g.toString
g=B.a2(g,C.z,j)
g=g==null?b5:g.w
g=g==null?b5:g.gS()
if((g==null?C.w:g).Z(1)>=1.5)g="\n"
else g=b7.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new D.D7(new B.N(m,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(n+g+b7.a.c.c4(a7.d),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.c4(AU.qa,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,new G.ax("today-later-lead-"+a7.a,i)),b5,b5,new A.lM2(b7,a7),!1,b5,!1,b5,b5))}a8=D.Gw(q,52,s,A0.nA)
s=new E.e(b7.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(p=y.x,o=0;o<5;++o){a9=H.bS[o]
n=a9.a
m=a9.b
j=E.aW(m,b7.a.c.b.b)
g=b7.c.q(h)
g=g==null?b5:g.w.c
g=W.ep(b5,b5,b5,b5,b5,b5,b5,b5,new B.aJ((g==null?$.bF():g).a.db,p),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,X.aS,b5,b5)
d=b7.a.c
m=E.aW(m,d.b.b)
b0=d.jk(n)
A:{if(b0!=null){d=b7.a.c.b.b
d=E.aW(b0.b,d)
break A}d=new E.e(b7.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new D.D7(new B.N(m,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(d,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.a6(!0,new B.u(24,24,new Bb.GR(C.K,w,w,w,w,Bc.eF,new D.Et(j,b5,w,g,new G.ax("today-team-lead-"+n,i)),b5),b5),b5),b5,b5,b5,!1,b5,!1,b5,b5))}b1=D.Gw(q,52,s,A0.m9)
s=b7.a.c.jw(H.iS)
b2=Q.lm(new A.lM3(b7,u),b7.a.c.a.e.$0(),s,y.k)
s=new A.lNl()
b3=new G.cp(A.oDx(b7),b7.w)
b4=new G.cp(A.oDT(b7),b7.y)
q=b7.a.c.b.b
p=$.dn()
n=new E.e(q).gcr()[B.b5(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new E.e(q).hI(p)
q=b7.c
q.toString
q=D.bH(q)
if(q==null)q=$.bF()
j=b7.c
j.toString
j=D.bH(j)
if(j==null)j=$.bF()
j=B.d(n+m+p,b5,b5,b5,b5,b5,b5,b5,b5,b5,q.b.e.u(j.a.cy),b5,b5,b5,b5,b5)
q=new E.e(b7.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
p=b7.c
p.toString
p=D.bH(p)
q=B.a([B.h(B.a([j,B.J(b5,b5,b5,B.d(q,b5,b5,b5,b5,b5,b5,b5,b5,b5,(p==null?$.bF():p).b.b,b5,b5,b5,b5,b5),!1,b5,b5,b5,b5,b5,!1,b5,!1,b5,b5,!0,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,C.o,b5)],r),C.v,b5,C.b,C.j,4,C.c)],r)
if(x)C.d.D(q,B.a([U.lT(b5,B.a([new U.fu(b5,b5,B.a([b3,C.an,b4],r))],y.S),A_.nY,R.dC,R.fE),A.oCR(b7,l,b1,t.length!==0),F.C(B.a([F.R(s.$1(B.a([a5,a8],r)),1),F.R(b2,1)],r),C.v,b5,C.b,C.j,24,b5,b5)],r))
else C.d.D(q,B.a([b3,b4,B.iy(l,b7.x,b5,b5),a5,b1,b2,a8],r))
return s.$1(q)},
$S:10}
A.lM_.prototype={
$1(d){return d.y},
$S:z+1}
A.lM0.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lM1.prototype={
$0(){return this.a.bv(H.fa)},
$S:0}
A.lM2.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lM3.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new E.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(D.zv(!1,k,k,!1,k,k,k,B.d(new E.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=y.O,t=this.b,s=e.b;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Z())
q=r.b
p=q.a
switch(p[1].a){case 0:o=P.cW
break
case 1:o=AP.lH
break
case 2:o=Al.zf
break
case 3:o=Ai.kD
break
default:o=k}n=j.a.c
n=new E.e(n.b.b).l5(q,n.cX(p[3]))
m=j.a.c.b.b
l=E.aW(p[4],m)
p=p[0]
s.toString
p=new E.e(m).oS(p,s)
h.push(new D.D7(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(l+t+B.jF(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c4(o,18,k,k,k,k,k,k,k,k,k,k,k,new G.ax("today-feed-lead-"+r.a,u)),k,k,k,!1,k,!1,k,k))}return D.Gw(h,52,i,Bf.pL)},
$S:z+29}
A.lNl.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lF_.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=o.c
n.toString
n=D.bH(n)
if(n==null)n=$.bF()
x=o.c
x.toString
x=D.bH(x)
if(x==null)x=$.bF()
x=D.iU(n.a,x.d.a.d)
o=o.c
o.toString
o=D.bH(o)
o=B.b3((o==null?$.bF():o).d.a.d)
n=y.p
w=B.a([],n)
for(v=G.a_(d.d,0,y.l),u=J.P(v.a),v=v.b,t=new G.a0(u,v),s=d.r;t.B();){r=t.c
r=r>=0?new B.v(v+r,u.gF()):B.M(B.Z())
q=B.a([],n)
if(r.a>0)q.push(new D.YO(s==null?52:s,2,p))
q.push(r.b)
C.d.D(w,q)}return new D.fL(x,new B.fV(o,p,C.au,B.h(w,C.k,p,C.cU,C.f,0,C.c),p),d.a)},
$S:z+30}
A.lF0.prototype={
$3$level(d,e,f){var x=f?R.fE:R.m6
return U.lT(null,B.a([new U.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A_.nY,R.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lFT.prototype={
$2(d,e){var x=y.be
return new D.v0(this.a,Av.F7(C.K,new B.aI(this.b,null),null,new B.bh(y.m.a(e.a),new B.bk(0.96,1,x),x.l("bh<bK.T>"))),null)},
$S:z+31}
A.lH2.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lHw.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new E.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new E.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.oDf(t,new A.lI7(r,t,48*C.i.G(s,1,1.6),s,v.d,v.e)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lI7.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.Eu(B.d(new E.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.lHW(d),!1,!1)],y.K),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new A7.bV(E.aW(t.b,s.b.b),q,q,q,q,B.a([s.c4(t.d)],v),q,!0,t.a))}x=r.f
return D.cKq(m,A7.qB(!0,j,q,new A.lHX(n),new A.lHY(n),q,q,new A.lHE(n,x,l),new A.lHF(x),l*k,q,new A.lHG(d),q,p),o)},
$S:z+2}
A.lHW.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lHG.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+32}
A.lHY.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bFf(e.a,!0,x,x,e.b,x,x,x,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,x,new A.lHz(e),B9.k4,!1,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x)},
$S:z+33}
A.lHz.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.lHX.prototype={
$1(d){var x=null
return new B.n(AF.aX,B.d(new E.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.lHE.prototype={
$3(d,e,f){var x,w,v=null,u=B.d(e.a,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
if(f.k(0,C.t)){x=this.a.a.c.b.b===H.ao?A4.aC3:A4.aBI
x=B.b6(x,v,v,this.b.cy,v,v,v,v,v,v,v,16,v,v)}else x=v
w=B.ag(y.cD)
if(f.k(0,C.t))w.E(0,C.T)
if(f.k(0,C.B))w.E(0,C.B)
return D.atM(v,!1,u,w,W.ep(v,v,v,v,v,v,v,v,v,v,v,v,new B.aJ(new B.E(0,this.c),y.as),v,v,v,v,v,v,v,v,X.aS,v,v),x)},
$S:z+34}
A.lHF.prototype={
$3(d,e,f){var x=null
return B.h(B.a([e,new F.au(1,C.R,new D.fL(D.iU(this.a,12),new B.n(AQ.b1,f,x),x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:123}
A.lGx.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new E.e(t).ob(s)
u=new E.e(u.a.c.b.b).oK(x)
t=w.e
t=w.d?t.cy:t.dx
return new B.hf(B.J(v,v,v,A8.cK(C.F,B.d(x,M.ji,v,v,v,v,v,v,v,v,w.c.a.v6(t,A2.a5,43,1.12),v,C.U,v,v,v),A5.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lH3.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.aW(x.c.b,v)}else v=new E.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jh,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:332}
A.lH4.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lH5.prototype={
$2(d,e){var x,w,v=this,u=null,t=B.b6(Ac.pj,u,u,u,u,u,u,u,u,u,u,14*C.i.G(v.a,1,1.4),u,u),s=v.b.a.c,r=s.b.b,q=D.O5(!1,B.d(new E.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),t,Ab.hI,s.goq())
t=v.c.length===0
s=t?u:v.d
x=D.kN(B.d(new E.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,Ab.i1,s)
if(v.e)w=Aa.tr(q,u,u,u,x,8)
else{t=t?u:v.d
w=D.O5(!1,B.d(new E.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),Ad.aCM,u,t)}t=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,t,v.f,u),w],y.p),C.k,u,C.cU,C.f,12,C.c)},
$S:16}
A.lK4.prototype={
$4(d,e,f,g){var x=null,w=this.b
return new D.fL(D.iU(this.a,10),new B.n(C.dD,B.J(x,x,x,B.h(B.a([B.d(e,x,x,x,x,x,x,x,x,x,w.r,x,x,x,x,x),A8.cK(C.F,B.d(f,x,x,x,x,x,x,x,x,x,w.c.d5(A2.a5),x,x,x,x,x),A5.aB)],y.p),C.k,x,C.cU,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),x),new G.ax("today-stat-"+d,y.O))},
$S:383}
A.lJQ.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.S(d,C.z)
p=p==null?q:p.gS()
p=(p==null?C.w:p).Z(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).dI(w.gj7().length)
u=new E.e(x.a.c.b.b).aX(r.b)
w=x.a.c.b.b
t=new A.dFo(new E.e(w),r.c,e.b/p<230,q)
p=r.d
s=y.p
s=B.a([U.lT(q,B.a([new U.fu(q,q,B.a([p.$4("tasks",new E.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,p.$4("hours",new E.e(x.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],s))],y.S),Az.YU,R.dC,R.fE)],s)
if(e.d<1/0)s.push(F.R(t,1))
else{p=B.S(d,C.z)
p=p==null?q:p.gS()
s.push(new B.u(q,136*C.i.G((p==null?C.w:p).Z(1),1,1.5),t,q))}return B.h(s,C.k,q,C.b,C.j,12,C.c)},
$S:16}
A.lFr.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.lFq.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.c
n.toString
n=D.bH(n)
x=(n==null?$.bF():n).a
n=D.iU(x,6)
w=x.dx
v=x.a===C.I?0.64:0.52
u=n.Iz(B.z(x.r,w,v))
v=q.b
o=B.d(E.aW(v.b,o.a.c.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
n=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=v.y
if(t)w=W.ep(p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,X.aS,p,new B.aJ(B.dl(p,p,w,p,C.kj,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p),y.e))
else w=q.d?W.ep(p,p,p,p,p,p,p,p,new B.aJ(x.cy,y.x),p,p,p,p,p,p,p,p,p,p,p,p,X.aS,p,A6.b4Q):p
s=t||e.k(0,C.B)?1:0
r=x.k2
s=u.IF(e.k(0,C.t)?r:r.C(0),s)
return D.zv(!1,new D.kt(p,s,B.b9(t?B.b6(P.cW,p,p,x.cy,p,p,p,p,p,p,p,17,p,p):p,24,p),new G.ax("today-plan-lead-"+v.a,y.O)),p,!1,p,w,n,o,p,p)},
$S:z+35}
A.jeL.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.j7A.prototype={
$2(d,e){var x,w,v,u=null,t=C.i.G(e.b*0.55,0,20),s=this.a,r=s.c,q=r<=0
if(q)x=0
else{w=e.d
r=w*r
x=C.i.G(r<t?t:r,0,w)}r=this.b
w=t/2
v=D.iU(r,w)
if(q)s=new B.u(t,2,new B.aA(r.dx,!0,u,u),u)
else{q=B.b3(w+2)
s=s.d?AJ.e3(r.CW,1,C.O,2):u
w=new B.ad(new B.ai(u,u,s,q,u,u,u,C.V),C.S,new B.u(t,x,new D.fL(D.xD(r,w).oA(0),u,u),u),u)
s=w}return B.Q(new B.u(t,u,new D.fL(v,new B.a7(As.be,u,u,s,u),u),u),u,u)},
$S:100}
A.m_N.prototype={
$1(d){return new D.a4o(d,null)},
$S:z+37}
A.m_s.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new E.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.cKq(B.a([new D.Eu(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZU(d),!1,!1),new D.Eu(B.d(new E.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZW(d),!1,!0),new D.Eu(B.d(new E.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZX(d),!0,!1)],y.K),u,v)},
$S:z+2}
A.lZU.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZW.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZX.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m0q.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lZ3.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.a,j=k.a.c
if(!j.f){j=j.b.b
x=B.d(new E.e(j).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.atP(D.atU(B.a([D.O5(!1,B.d(new E.e(j).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.lYs(k))],y.p),l,l,N.FQ,x),l,!1,!0,l)}w=B.a2(d,C.aa,y.w).w.a.a
j=B.a([],y.d)
for(x=G.a_(B.a([new B.v(k.w,K.aG),new B.v(k.x,K.bp),new B.v(k.y,K.bp),new B.v(k.z,K.aG)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new G.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=k.a.c.b.b
j.push(new D.a4q(r.a,new E.e(t).gki()[s].a,new E.e(t).gki()[s].b,r.b))}x=k.a.c
v=x.CW
if(w<600)u=K.bl
else u=w<1024?K.cx:K.bM
t=x.as
q=B.a([],y.T)
for(p=0;p<4;++p){o=H.bJ[p]
n=new E.e(k.a.c.b.b)
m=o.a
q.push(new O.dU([n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][m],new B.c4(A3.rr[m],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}n=k.a.c.r.a
switch(n){case 0:m=A.oE9(k)
break
case 1:m=A.oAA(k)
break
case 2:m=A.oBx(k)
break
case 3:m=A.oBj(k)
break
default:m=l}return D.nzE(B2.us(B.J(l,l,l,m,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,l),new A.lYt(k),q,!1,u,l,l,new A.lYu(k),l,new A.lYv(k),n,t==null),x.gpF(),v,j)},
$S:135}
A.lYs.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(H.bj)
return null},
$S:0}
A.lYv.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lYt.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=f.b,k=l===K.bM,j=l===K.cx,i=f.a,h=i.k(0,C.Y)
l=this.a
x=l.c
x.toString
x=D.bH(x)
w=(x==null?$.bF():x).a
if(h)v=k&&w.a===C.I?w.db:w.cy
else v=w.dx
u=B.mZ(e.b,new B.bb(20,m,m,m,m,v,m,m,m),m)
x=e.a
l=l.c
if(k){l.toString
l=D.bH(l)
l=(l==null?$.bF():l).b.e}else{l.toString
l=D.bH(l)
l=(l==null?$.bF():l).b.r}l=D.MN(l.u(v),w)
t=B.d(x,m,m,m,m,m,m,m,m,m,l,k?C.W:C.a1,m,m,m,m)
if(!k)s=D.iU(w,14)
else s=h?D.ewY(w,m,12):D.bsz(w,m,1,0,12)
r=w.b.C(0)
l=h||i.k(0,C.B)||i.k(0,C.T)?s:D.tO(r,m,m,C.E,C.E,v,C.E,0,0,C.E,r,14,N.lB,m,m,m,r,0)
q=w.k2
p=l.rY(i.k(0,C.t)?q:q.C(0))
l=k?12:1
q=k?10:6
o=y.p
if(k)o=F.C(B.a([u,F.R(t,1)],o),C.h,m,C.b,C.j,12,m,m)
else{o=B.a([u],o)
if(!j)o.push(t)
o=B.h(o,C.h,m,C.b,C.f,2,C.c)}n=new B.n(AX.eK,new D.fL(p,new B.n(new B.K(l,q,l,q),o,m),m),m)
return j?D.nbA(n,x):n},
$S:z+38}
A.lYu.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=e.a
if(l===K.bl){l=this.a
x=l.c
x.toString
x=D.bH(x)
w=(x==null?$.bF():x).b.r
x=B.a([],y.t)
for(v=y.I,u=y.w,t=0;t<4;++t){s=H.bJ[t]
r=new E.e(l.a.c.b.b)
r=[r.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),r.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),r.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),r.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s.a]
q=d.q(v).w
p=B.a2(d,C.z,u)
p=p==null?m:p.w
p=p==null?m:p.gS()
if(p==null)p=C.w
x.push(C.i.cc(Ah.ks(m,new B.bQ(r,m,m,C.a2,m,m,m,m,m,m,w),q,p)+18))}o=C.d.cK(x,new A.lXO((B.a2(d,C.aa,u).w.a.a-8)/4))
l=B.a([],y.p)
for(v=e.b,t=0;t<4;++t){s=H.bJ[t]
u=o?1:x[s.a]
l.push(new F.bn(u,C.a8,v[s.a],m))}return D.bEb(G.eq(!0,new B.n(AH.pc,F.C(l,C.h,m,C.b,C.j,0,m,m),m),!0,!1,C.H,!0,!1),C.fq)}n=l===K.bM
l=n?240:68
x=n?15:8
v=n?C.F:C.K
u=this.a
r=u.c
if(n){r.toString
r=D.bH(r)
if(r==null)r=$.bF()
u=u.c
u.toString
u=D.bH(u)
if(u==null)u=$.bF()
u=B.d("Stint",m,m,m,m,m,m,m,m,m,D.MN(r.b.c,u.a),m,m,m,m,m)}else{r.toString
u=D.bH(r)
u=B.b6(B3.r8,m,m,(u==null?$.bF():u).a.cy,m,m,m,m,m,m,m,m,m,m)}u=B.a([new B.u(m,56,new B.n(new B.af(x,0,8,0),new B.a7(v,m,m,u,m),m),m),AI.bq],y.p)
C.d.D(u,e.b)
return new B.u(l,m,D.bEb(G.eq(!0,new B.n(B4.jp,B.h(u,C.k,m,C.b,C.j,0,C.c),m),!0,!1,C.H,!0,!0),C.fr),m)},
$S:z+39}
A.lXO.prototype={
$1(d){return d<=this.a},
$S:41}
A.m0N.prototype={
$3(d,e,f){return new E.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+40}
A.kOd.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz().b,u=new A.kOe(w),t=new A.kOf(v),s=t.$1(C.ae),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.I
break}return D.nzh(q,new A.kOa(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kOb(u),new A.kOc(u),M.ia,s,"Stint")},
$S:z+41}
A.kOe.prototype={
$1(d){var x=this.a
return new A.cmr(x.gfz(),x.e)},
$S:7}
A.kOf.prototype={
$1(d){var x=this.a,w=D.o55(x.r,x.f,d)
if(x.c)return w.lD(Bj.i_)
return w},
$S:z+42}
A.kOb.prototype={
$1(d){return B.a([A.nky(this.a)],y.ci)},
$S:152}
A.kOc.prototype={
$1(d){return A.nky(this.a)},
$S:106}
A.kOa.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oF(!0,q)
r=this.a
x=B.az(y.c7,y.aI)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kO8(r))}e.toString
return new Q.ho(s,B.hy(Bi.Dr(new AK.hx(x,e,t),new A.kO9(r)),q),t)},
$S:z+28}
A.kO9.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i6()},
$S:0}
A.kO8.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mcB.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function aliases(){var x=A.cdz.prototype
x.bst=x.aU
x.bsu=x.aw})();(function installTearOffs(){var x=a._instance_0u
x(A.c03.prototype,"giw","cd",7)
var w
x(w=A.brt.prototype,"gia","hl",6)
x(w,"giq","ec",7)
x(w,"gkT","i6",6)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.cdz,F.iO)
w(A.cYg,A.cdz)
w(A.cY2,A.cYg)
v(B.dR,[A.hbl,A.iis,A.ihH,A.ihJ,A.lf2,A.lhi,A.liR,A.l9q,A.l9r,A.l94,A.l9s,A.l8j,A.l80,A.l8k,A.l8l,A.lgg,A.lg4,A.lfw,A.lfH,A.leJ,A.laQ,A.laP,A.laO,A.laN,A.lcJ,A.lcK,A.mbm,A.lxI,A.lrx,A.lrz,A.lt4,A.lsj,A.lte,A.lwY,A.lwZ,A.ltU,A.ltS,A.ltR,A.ltQ,A.ltP,A.iMk,A.iMj,A.iMi,A.lNX,A.lM0,A.lM1,A.lM2,A.lHw,A.lHW,A.lFr,A.lZU,A.lZW,A.lZX,A.m0q,A.lYs,A.kO9,A.kO8])
w(A.cE0,B.ba)
v(B.k,[A.c_O,A.aU2,A.bRs,A.cmr])
v(B.m,[A.c03,A.c0z,A.brt,A.edV])
v(B.dV,[A.iEx,A.iEy,A.iKc,A.iJQ,A.iGz,A.iGy,A.ihY,A.lll,A.ll6,A.lki,A.ljH,A.liT,A.lhd,A.lcI,A.lcf,A.m3O,A.lxr,A.lry,A.lw9,A.lwc,A.iNe,A.lMU,A.lM3,A.lFT,A.lHY,A.lH4,A.lH5,A.lJQ,A.jeL,A.j7A,A.lZ3,A.lYu,A.kOd,A.kOa])
v(B.d7,[A.iF7,A.iF9,A.iGo,A.iGp,A.iGr,A.iFJ,A.iFK,A.iGs,A.iGt,A.iGu,A.iGv,A.iGw,A.iGx,A.ii5,A.ihI,A.kfN,A.llM,A.llL,A.llA,A.lkn,A.lkm,A.lkk,A.lkl,A.lgv,A.liM,A.lhj,A.liN,A.liO,A.lhh,A.liP,A.lhg,A.liQ,A.lhe,A.l8g,A.l8i,A.la4,A.lfG,A.ld7,A.lbA,A.lbB,A.lbC,A.lbD,A.ld6,A.lcg,A.mbT,A.mbR,A.mbn,A.mbU,A.mbl,A.lxZ,A.lqS,A.lqR,A.lsv,A.lsu,A.lxk,A.lwA,A.lw5,A.lw6,A.lw7,A.lw8,A.lwa,A.iMP,A.iMQ,A.iMR,A.lM_,A.lNl,A.lF_,A.lF0,A.lH2,A.lI7,A.lHG,A.lHz,A.lHX,A.lHE,A.lHF,A.lGx,A.lH3,A.lK4,A.lFq,A.m_N,A.m_s,A.lYv,A.lYt,A.lXO,A.m0N,A.kOe,A.kOf,A.kOb,A.kOc,A.mcB])
v(B.i,[A.bYj,A.dFo,A.dB8])
w(A.clV,B.jI)
w(A.bra,B.t7)
x(A.cdz,B.bI)})()
B.cz(b.typeUniverse,JSON.parse('{"cY2":{"iO":[],"bI":["iO"],"O":[],"aY":[]},"cYg":{"iO":[],"bI":["iO"],"O":[],"aY":[]},"cE0":{"ba":[],"aU":[],"b":[]},"c_O":{"k":[],"b":[]},"aU2":{"k":[],"b":[]},"c0z":{"m":["aU2"]},"brt":{"m":["cmr"]},"bRs":{"k":[],"b":[]},"cmr":{"k":[],"b":[]},"c03":{"m":["c_O"]},"bYj":{"i":[],"b":[]},"clV":{"jI":[]},"bra":{"t7":[]},"dFo":{"i":[],"b":[]},"dB8":{"i":[],"b":[]},"edV":{"m":["bRs"]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cA<r>"),h:x("eS"),k:x("aX"),I:x("e2"),C:x("Ex<en>"),J:x("Ex<A>"),V:x("rz<eS>"),q:x("rz<ef>"),o:x("rz<l>"),f:x("rz<ek>"),_:x("rz<el>"),n:x("rz<r>"),D:x("Gv"),E:x("o<KZ>"),M:x("o<atI>"),K:x("o<Eu>"),u:x("o<O6>"),G:x("o<a4l>"),P:x("o<Ex<en>>"),Q:x("o<Ex<A>>"),Z:x("o<rz<eS>>"),a:x("o<rz<ef>>"),g:x("o<rz<l>>"),Y:x("o<rz<ek>>"),j:x("o<rz<el>>"),cT:x("o<rz<r>>"),F:x("o<D8>"),cl:x("o<Su>"),ad:x("o<Oc>"),d:x("o<a4q>"),R:x("o<fM>"),c:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dN<m<k>>,jv)>"),L:x("o<+label,run(l,~())>"),ci:x("o<d5<@>>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),cw:x("o<r>"),t:x("o<x>"),r:x("al<fk>"),z:x("al<m<k>>"),c1:x("al<c0z>"),bq:x("al<brt>"),w:x("eT"),W:x("en"),b:x("+(dN<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),c7:x("h_"),cN:x("qI"),v:x("F9"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),be:x("bk<r>"),aF:x("lE<l>"),O:x("ax<l>"),cb:x("ax<l?>"),l:x("b"),cD:x("V"),x:x("aJ<f?>"),as:x("aJ<E?>"),e:x("aJ<aD?>"),bw:x("bk2"),y:x("A"),i:x("r"),bL:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){L.cCa=new D.YO(0,2,null)
L.dCQ=new B.c4(Au.k3,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dCY=new B.c4(An.L8,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dD7=new B.c4(P.cW,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dDA=new B.c4(P.h4,18,null,null,null,null,null,null,null,null,null,null,null,null)
L.dE4=new B.c4(Ai.kD,null,null,null,null,null,null,null,null,null,null,null,null,A6.b4y)
L.cCI=new D.atR(null,25,null)
L.ekC=new B.n(I.b3,L.cCI,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pfe","oav",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nqE(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(Q.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["6ScR5nVNuGLgQF55QB9wPLa9nkw="]=a.current})($__dart_deferred_initializers__);