((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Aj,A1,Ak,Al,A2,G,P,Am,A3,A4,An,Ao,Ap,Aq,Ar,As,At,Au,Av,Aw,V,Ax,Ay,A={cXa:function cXa(d,e,f,g,h){var _=this
_.bW=d
_.bP=e
_.cf=f
_.cI=null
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
_.dx=$},hat:function hat(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cXo:function cXo(){},ccp:function ccp(){},cCO:function cCO(d,e,f){this.e=d
this.c=e
this.a=f},
nN5(d){var x,w,v,u,t,s=null,r=T.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).aW(q)
w=new E.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).aW(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=K.dS
break A}t=K.eR
break A}r=A.naf(u,v?s:new E.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).aW(o)
u=new E.e(d.a.c.b.b).mF(o)
return B.a([r,A.naf(s,s,new E.e(d.a.c.b.b).pX(n),w,s,x,u)],y.cl)},
ovs(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pg(x.gpy(),t)
x=A.naf(u,u,new E.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nML(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=T.wc(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).gl9()
s=T.wd(s)
return B.h(B.a([D.b42(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),D.cJ5(new D.bEa(t.c,t.a,t.b,p,0,60,r,s,x),x,I.b3,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nMr(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new E.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=D.bH(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.bF():m).b.f,w,w,w,w,w))}else{o=new E.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=D.bH(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.bF():m).b.f,w,w,w,w,w)
n=d.a.c
m=new E.e(n.b.b).j(v,u,t,s)
n=T.wa(n)
x=d.a.c
C.d.D(p,B.a([o,new D.bEv(n,m,new A.keO(d),new E.e(x.b.b).gl9(),T.wb(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([D.b42(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),D.cJ5(p,w,I.b3,w)],q),C.k,w,C.b,C.j,0,C.c)},
oz1(d){var x=null
return B_.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.lkI(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lkJ(d),y.H)},
oyr(d){return new A.ldZ(d)},
nOI(d){var x
d.e.fJ(I.ds)
x=d.a.c
new A.lfs().$1(x.c)
x.W()},
oyL(d){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gjo(),j=J.hg(d.a.c.z.a[3])&&l.gne()
m=d.a.c
x=m.b.b
w=B.d(new E.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=y.p
u=D.b49(B.a([D.fp0(B7.v7,n,m.gdU(),n,new E.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giB()],v),n,w)
w=d.a.c.b.b
w=B.a([D.ny9(d.e,new E.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.lhJ(d),new E.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aI(new A.lhK(d,l),n)],v)
if(l.gj_()>0){m=B.a([],v)
x=l.a
if(x!==M.fl)m.push(D.nxZ(B.d(new E.e(d.a.c.b.b).tk(x),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.lhL(d),!0))
for(x=l.d,x=x.gaO(x);x.B();){t=x.gF()
m.push(new D.a43(new B.N(d.a.c.c4(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.lhM(d,t),n))}for(x=l.e,x=x.gaO(x);x.B();){t=x.gF()
m.push(new D.a43(new B.N(d.a.c.cW(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.lhN(d,t),n))}w.push(Ag.i3(m,I.av,8,8))}if(d.a.c.e)w.push(A.oxj(d))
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
if(j){t=A.oyr(d)
v.push(D.kM(B.d(new E.e(d.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,t))}r=D.atK(v,n,m,N.FM,x)
m=d.a.c
if(m.y!==M.ep){x=B.aL(w,y.l)
x.push(d.jR(new A.lhO(r)))
return D.nad(A.atF(B.h(x,C.k,n,C.b,C.j,12,C.c),n,!1,!0,u),m.gdU())}m=d.c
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
return D.nad(A.atF(new G.a5(new A.lhQ(p,d,q,w,k,r,o,new B.aj(m,m)),n),n,!0,!1,u),x.gdU())},
oxj(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nOb(d,V.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.fr4(B.d(new E.e(m.b.b).om(V.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,N.KZ),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(I.K,B.a([m,D.Gn(Ak.v6,p,x.gol(),p,new E.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.ax,C.y,I.K,8,8,p)
m=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.E)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.my(o)
q.D(0,r.d)
r=new V.lE(q,u).gaf(0)===0?p:s.d
v.push(new D.KU(s.a,r,s.e,p))}return F.bc(I.fm,B.a([x,D.na7(!0,v,m)],w),I.ax,C.y,I.K,8,8,p)},
oxy(d,e){var x,w,v,u,t,s,r=null,q=e.a,p=y.N,o=B.cs([q],p),n=d.a.c
if(n.e)x=V.fI(n.d,p).a.k(0,q)
else{p=n.as
x=(p==null?r:p.b.a)===q}p=d.a.c
if(p.e)p=B.b6(x?Ao.tw:Ac.pj,r,r,r,r,r,r,r,r,r,r,r,r,r)
else p=new B.a6(!0,new D.Em(p.cW(e.e),r,32,r,r),r)
n=d.a.c
w=B.d(E.aW(e.b,n.b.b),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
n=n.c4(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
t=D.zt(!1,p,new A.l8n(d,e),x,!1,r,B.d(n+u+new E.e(v).hH(e.f),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),w,r,r)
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
w=B.a([F.R(D.nyc(t,B.a([new D.O6(n,new A.l8o(d,o,e),v,!1),new D.O6(B.d(new E.e(w.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),new A.l8p(d,o),B.b6(Af.nj,r,r,r,r,r,r,r,r,r,r,r,r,r),!0)],y.ad)),1)],y.p)
if(!d.a.c.e)w.push(new B.n(AW.mh,A.oxH(d,o,q),r))
return F.C(w,C.h,r,C.b,C.j,0,r,r)},
nOb(d,e){var x,w,v,u=null,t=e.gf6(e)&&J.n8(d.a.c.z.a[3],new A.l7d(e)).cJ(0,new A.l7f()),s=d.a
if(t){x=s.c
w=new E.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=s.c
w=new E.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=D.cJi(B.b6(P.cW,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,x,new A.l7g(d,e,t))
s.toString
w=w.b.b
s=B.d(new E.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
s=D.cJi(B.b6(AV.FW,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,s,new A.l7h(d,e))
w=B.d(new E.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
return B.a([x,s,D.cJi(B.b6(Af.nj,u,u,u,u,u,u,u,u,u,u,u,u,u),!0,w,new A.l7i(d,e))],y.G)},
oxH(d,e,f){var x=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.ny5(!0,new A.l91(d,f),A.nOb(d,e),x)},
bpB(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpB=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$bpB)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpB,w)},
nOw(d,e){return A.bpB(d,e,new A.lfd(d,e))},
eiJ(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$eiJ=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.nj0(null,new A.leD(d),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eiJ)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpB(d,e,new A.leE(d,e,u)),$async$eiJ)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$eiJ,w)},
l9y(d){return A.oxU(d)},
oxU(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$l9y=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.nj0(new A.lc3(u,d),new A.lc4(u,d),new E.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new E.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l9y)
case 2:return B.ap(null,w)}})
return B.aq($async$l9y,w)},
oya(d){return new A.ldF(d)},
oEK(d){return new G.a5(new A.m2L(d),null)},
nj0(d,e,f,g,h,i){var x,w,v=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.d(h,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=d==null?v:new A.maI(d,i)
return D.ewC(new A.maK(e),g,w,x,i)}return D.n0p(new A.maL(d,h,e,f,i),g,i)},
ozZ(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=A9.eL[x]
v=new E.e(d.a.c.b.b)
q.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.nah(new A.lwW(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.b49(B.a([d.giB()],r),t,q)
r=d.c
r.toString
r=B.a2(r,C.ab,y.w).w
return A.atF(A.ngK(d,d.jR(new A.lwF(u,d,s))),t,r.a.a>=1024,!0,q)},
nP9(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qf(w.Q)
w=d.a.c.b.b
return F.C(B.a([D.Gn(Aq.FZ,x,new A.lqu(d),x,new E.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.R(B.J(x,x,x,new B.a6(!0,new G.a5(new A.lqv(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.Gn(Ar.TE,x,new A.lqw(d),x,new E.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
ozm(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
a4.toString
a4=D.bH(a4)
if(a4==null)a4=$.bF()
x=a5.a.c
w=x.Q
v=x.ml(w)
x=a5.c
x.toString
x=B.S(x,C.z)
x=x==null?a3:x.gR()
u=(x==null?C.w:x).Z(1)>=1.6
if(v.length===0)return D.atK(C.aC,Aw.tx,a3,N.FM,B.d(new E.e(a5.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))
x=a5.a.c.pt(w,a6)
t=B.a([],y.u)
for(s=a5.a.c.nj(w),r=s.length,q=y.p,p=y.R,a4=a4.a.dx,o=0;o<s.length;s.length===r||(0,B.H)(s),++o){n=s[o]
m=new E.e(a5.a.c.b.b).ni(n)
if(u)l="\n"
else l=a5.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).aW(k.hq(w)[B.b5(n)-1])
l=B.a([new B.bP(l+k,a3,a3,C.a2,a3,a3,a3,a3,a3,a3,new B.aD(!0,a4,a3,a3,a3,a3,a3,C.aF,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],q)
for(j=C.d.gaO(v),i=new B.mb(j,new A.lpO(n));i.B();){h=j.gF()
g=a5.a.c.b.b
f=h.a
e=E.aW(f[3],g)
g=new E.e(g).fN(f[5])
d=new E.e(a5.a.c.b.b).fN(f[1])
a0=a5.a.c
a1=a0.b.b===H.ao?"\u060c ":" \xb7 "
a0=a0.c4(f[4])
a2=u?"\n"+new E.e(a5.a.c.b.b).aW(f[1]-f[5]):""
f=u?a3:new B.N(new E.e(a5.a.c.b.b).aW(f[1]-f[5]),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
k.push(new D.D3(new B.N(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.N(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,a3,f,a3,!1,a3,!1,a3,a3))}t.push(new D.O0(new B.N(a3,new B.bP(m,l,a3,C.a2,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.h(k,C.k,a3,C.b,C.j,0,C.c),!1,a3,n,a3))}return D.nxV(t,x,Be.dF,!0,new A.lpP(a5,w),y.k)},
lr4(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lr4=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.nj0(new A.lrr(d,u),new A.lrs(d,u),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lr4)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.n0t(t,B.d(new E.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lr4,w)},
nPi(d){return new A.ls1(d)},
ozw(d){return new A.lsb(d)},
lvL(d){var x=0,w=B.ar(y.H),v
var $async$lvL=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(D.n0p(new A.lwh(d),v,y.y),$async$lvL)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fd(H.bj)}return B.ap(null,w)}})
return B.aq($async$lvL,w)},
ozL(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.lvx(),a7=new E.e(a5.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
a4=a4.cW("maya")
x=B.d(a8.a.c.cW("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.zt(!1,new D.Em(a4,g,32,g,g),g,!1,g,g,B.d(new E.e(w).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g)
w=B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.Gp(B.a([x,D.zt(!0,B1.G2,A.ozw(a8),!1,!1,g,g,w,g,g)],a4),g,a7,g)
a7=a8.a.c.b.b
w=new E.e(a7).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a7=new E.e(a7).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.Z)
for(t=y.V,s=0;s<3;++s){r=M.iw[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.ry(r,new B.N([q.j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.b44(u,a7,new A.lv2(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.n
x=B.a([new D.ry(0,B.d(new E.e(x).j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.cT)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.dI(C.i.a2(o*100))
l=m+"%"
x.push(new D.ry(o,new B.N(n.j(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.b44(x,u,new A.lv3(a5),t,y.i))
u=new E.e(a8.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.a)
for(p=y.q,s=0;s<4;++s){k=H.i7[s]
q.push(new D.ry(k,new B.N(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.b44(q,u,new A.lv4(a5),t,y.aa))
t=a8.a.c.b.b
q=D.atB(new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),!0)
p=a5.c
n=new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.J
j=D.Gp(B.a([a7,x,u,a6.$1(B.h(B.a([q,D.nae(!0,new A.lv5(a5),B.a([new D.Eq(!1,B.d(new E.e(t).j(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.Eq(!0,B.d(new E.e(t).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.Q),p,n,y.y)],a4),C.k,g,C.b,C.j,5,C.c))],a4),0,w,g)
w=a8.a.c.b.b
n=new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3)
p=a5.e
i=D.Gp(B.a([a6.$1(D.ny8(new A.lv6(a8),5,60,5,new A.lv7(a5),new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n,g)
n=a8.a.c.b.b
p=new E.e(n).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
h=D.Gp(B.a([D.zt(!1,Ay.x8,g,!1,g,g,g,B.d(new E.e(n).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g)],a4),g,p,g)
p=B.d(new E.e(a8.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.b49(B.a([a8.giB()],a4),g,p)
a4=a8.c
a4.toString
a4=B.a2(a4,C.ab,y.w).w
return A.atF(A.ngK(a8,new G.a5(new A.lv9(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
nPR(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
oCB(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.b49(B.a([D.Gn(B8.C5,x,d.gip(),x,new E.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.co(d.giB(),d.z)],y.p),x,v)
w=d.c
w.toString
w=B.a2(w,C.ab,y.w).w
return A.atF(A.ngK(d,d.jR(new A.lMU(d))),x,w.a.a>=1024,!0,v)},
ngK(d,e){var x,w,v,u=null,t=d.c
t.toString
x=y.w
if(!(B.a2(t,C.ab,x).w.a.a>=1024))return e
t=d.c
t.toString
w=B.a2(t,u,x).w
x=w.a.a
if(x>=1024)v=32
else v=x>=600?24:16
return new B.a7(C.N,u,1,new B.t(new B.D(0,1136+2*v,0,1/0),new B.n(new B.K(v,24,v,32+w.r.d),e,u),u),u)},
oBi(d,e,f,g){var x,w=null,v=new A.lDX(d),u=new A.lDY(),t=e.e
t.toString
t=D.b42(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
x=f.e
x.toString
return B.h(B.a([u.$2(t,D.b42(B.d(x,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))),u.$3$level(B.iy(v.$1(e),d.x,w,w),v.$1(f),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oBH(d,e){var x,w,v,u=null,t=d.c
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
return w.dJ(O.tV(u,u,x.a.k4,u,u,new A.lEQ(x,e),u,u,!0,u,1,!1,new O.cg(t.a,(v==null?$.bF():v).w.gnW().b),u,u,u,1400,y.N))},
oBZ(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj6()
v=B.aM(w).l("aU<1>")
u=B.aL(new B.aU(w,new A.lG_(j),v),v.l("b7.E"))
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
w=w==null?l:w.gR()
q=(w==null?C.w:w).Z(1)
w=new A.lFu(d,j,s,x,t)
v=d.c
v.toString
v=D.bH(v)
v=D.iU(t,(v==null?$.bF():v).d.a.d)
p=d.a.c.b.b===H.ao?1:2.5
o=C.i.G(q,1,1.35)
p=B.eB(B.b9(new D.ku(l,x?D.xB(t,l):D.iU(t,l),l,l),10*o,AM.ny),new B.p(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.cy:t.dx
m=y.p
n=F.C(B.a([p,new F.au(1,C.R,B.d(o,AO.m7,l,l,l,l,l,l,l,l,s.e.u(n),l,l,l,l,l),l)],m),C.h,l,C.b,C.j,8,l,l)
p=i==null?l:i.a
o=d.c
o.toString
o=O.bS(o)!==K.aa?C.ac:AG.iq
p=B.a([n,O.fn(new A.lG0(x,d,i,s),l,C.dt,o,new G.aw(p,y.cb),l,new B.k1(t.dx,t.db),y.d1)],m)
if(x)p.push(B.d(d.a.c.c4(i.d)+A.nPR(d)+new E.e(d.a.c.b.b).on(j.a),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))
else{if(r!=null){o=r.a
o=o[1]===H.lc&&o[3]==="maya"}else o=!1
if(o){o=d.a.c
p.push(B.d(new E.e(o.b.b).l3(r,o.cW(r.a[3])),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}p=B.h(p,C.k,l,C.b,C.j,4,C.c)
o=d.a
if(k)k=w.$1(o.c.a.e.$0())
else{k=o.c.jw(C.eI)
k=Q.lm(new A.lG1(w),d.a.c.a.e.$0(),k,y.k)}return new G.a5(new A.lG2(q,d,u,new A.lGt(x,d,q,u,t),x,new D.fL(v,new B.n(A1.nh,B.h(B.a([p,k],m),C.k,l,C.cU,C.j,8,C.c),l),AK.lb)),M.iL)},
oCk(d){var x,w=$.dl(),v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0),u=d.a.c.jb(v),t=d.a.c.hq(v)
w=d.c
w.toString
w=D.bH(w)
if(w==null)w=$.bF()
x=d.c
x.toString
x=D.bH(x)
if(x==null)x=$.bF()
return new G.a5(new A.lIN(d,u,t,new A.lJ1(w.a,x.b)),null)},
oBr(d,e){var x,w,v,u,t=null,s=d.a.c,r=s.z.a[4]
r=r==null?t:r.b
x=e.a
w=r===x
v=s.c4(e.d)
u=w?v+A.nPR(d)+new E.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
return O.bA(t,!1,new A.lEn(d,e,u,w),e.y,t,!0,t,!0,t,t,!1,new G.aw("plan-"+x,y.O),!0,C.r,!1,t,t,t,new A.lEo(d,e),t,K.el,!1,t,E.aW(e.b,d.a.c.b.b)+", "+u,t,t,t,t)},
mXO(d){var x=0,w=B.ar(y.l),v
var $async$mXO=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(D.o1o(),$async$mXO)
case 3:v=new A.bQB(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mXO,w)},
nje(d){return AB.zF(new A.mbq(d),C.ac,null,C.ac,y.H)},
bZI:function bZI(d,e,f){this.c=d
this.d=e
this.a=f},
bZY:function bZY(){var _=this
_.e=_.d=$
_.c=_.a=null},
iDA:function iDA(d){this.a=d},
iDB:function iDB(d){this.a=d},
iEa:function iEa(d){this.a=d},
iEc:function iEc(d){this.a=d},
iJf:function iJf(d,e){this.a=d
this.b=e},
iIT:function iIT(d,e,f){this.a=d
this.b=e
this.c=f},
iFC:function iFC(d){this.a=d},
iFr:function iFr(d){this.a=d},
iFs:function iFs(d,e){this.a=d
this.b=e},
iFu:function iFu(d,e){this.a=d
this.b=e},
iFB:function iFB(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iEM:function iEM(d,e){this.a=d
this.b=e},
iEN:function iEN(d,e){this.a=d
this.b=e},
iFv:function iFv(d,e){this.a=d
this.b=e},
iFw:function iFw(d,e){this.a=d
this.b=e},
iFx:function iFx(d,e){this.a=d
this.b=e},
iFy:function iFy(d,e){this.a=d
this.b=e},
iFz:function iFz(d,e){this.a=d
this.b=e},
iFA:function iFA(d){this.a=d},
bXd:function bXd(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ihw:function ihw(d,e){this.a=d
this.b=e},
ih9:function ih9(d,e){this.a=d
this.b=e},
ih1:function ih1(d,e){this.a=d
this.b=e},
igM:function igM(d,e){this.a=d
this.b=e},
igL:function igL(d,e){this.a=d
this.b=e},
igN:function igN(d,e){this.a=d
this.b=e},
keO:function keO(d){this.a=d},
lkJ:function lkJ(d){this.a=d},
lkI:function lkI(d){this.a=d},
lkx:function lkx(d){this.a=d},
lki:function lki(d){this.a=d},
lk3:function lk3(d){this.a=d},
ljk:function ljk(d){this.a=d},
ljj:function ljj(d,e){this.a=d
this.b=e},
ljh:function ljh(){},
ljf:function ljf(d,e){this.a=d
this.b=e},
liE:function liE(d,e){this.a=d
this.b=e},
lji:function lji(d){this.a=d},
ldZ:function ldZ(d){this.a=d},
lfs:function lfs(){},
lhJ:function lhJ(d){this.a=d},
lgg:function lgg(d){this.a=d},
lhK:function lhK(d,e){this.a=d
this.b=e},
lgf:function lgf(d){this.a=d},
lhL:function lhL(d){this.a=d},
lge:function lge(){},
lhM:function lhM(d,e){this.a=d
this.b=e},
lgd:function lgd(d){this.a=d},
lhN:function lhN(d,e){this.a=d
this.b=e},
lgb:function lgb(d){this.a=d},
lhO:function lhO(d){this.a=d},
lhQ:function lhQ(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
lga:function lga(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l8n:function l8n(d,e){this.a=d
this.b=e},
l8o:function l8o(d,e,f){this.a=d
this.b=e
this.c=f},
l81:function l81(d,e,f){this.a=d
this.b=e
this.c=f},
l8p:function l8p(d,e){this.a=d
this.b=e},
l7d:function l7d(d){this.a=d},
l7f:function l7f(){},
l7g:function l7g(d,e,f){this.a=d
this.b=e
this.c=f},
l6Y:function l6Y(d,e,f){this.a=d
this.b=e
this.c=f},
l7h:function l7h(d,e){this.a=d
this.b=e},
l7i:function l7i(d,e){this.a=d
this.b=e},
l91:function l91(d,e){this.a=d
this.b=e},
lfd:function lfd(d,e){this.a=d
this.b=e},
lf1:function lf1(d,e){this.a=d
this.b=e},
leD:function leD(d){this.a=d},
les:function les(d,e){this.a=d
this.b=e},
leE:function leE(d,e,f){this.a=d
this.b=e
this.c=f},
ldF:function ldF(d){this.a=d},
lc4:function lc4(d,e){this.a=d
this.b=e},
lbF:function lbF(d,e){this.a=d
this.b=e},
lbc:function lbc(d,e,f){this.a=d
this.b=e
this.c=f},
lax:function lax(d,e){this.a=d
this.b=e},
l9N:function l9N(d,e){this.a=d
this.b=e},
lay:function lay(d,e){this.a=d
this.b=e},
l9M:function l9M(d,e){this.a=d
this.b=e},
laz:function laz(d,e){this.a=d
this.b=e},
l9L:function l9L(d,e){this.a=d
this.b=e},
laA:function laA(d,e){this.a=d
this.b=e},
l9K:function l9K(d,e){this.a=d
this.b=e},
lc3:function lc3(d,e){this.a=d
this.b=e},
lbG:function lbG(d,e){this.a=d
this.b=e},
lbH:function lbH(d,e,f){this.a=d
this.b=e
this.c=f},
lbd:function lbd(d){this.a=d},
m2L:function m2L(d){this.a=d},
ckL:function ckL(d,e){this.a=d
this.b=e},
bqN:function bqN(d,e){this.b=d
this.a=e},
maK:function maK(d){this.a=d},
maI:function maI(d,e){this.a=d
this.b=e},
mae:function mae(d,e){this.a=d
this.b=e},
maL:function maL(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mac:function mac(d,e){this.a=d
this.b=e},
mad:function mad(d){this.a=d},
lwW:function lwW(d){this.a=d},
lwF:function lwF(d,e,f){this.a=d
this.b=e
this.c=f},
lwo:function lwo(d,e,f){this.a=d
this.b=e
this.c=f},
lqu:function lqu(d){this.a=d},
lqv:function lqv(d,e){this.a=d
this.b=e},
lqw:function lqw(d){this.a=d},
lpP:function lpP(d,e){this.a=d
this.b=e},
lpO:function lpO(d){this.a=d},
ls1:function ls1(d){this.a=d},
lrs:function lrs(d,e){this.a=d
this.b=e},
lrr:function lrr(d,e){this.a=d
this.b=e},
lrg:function lrg(d,e){this.a=d
this.b=e},
lsb:function lsb(d){this.a=d},
lwh:function lwh(d){this.a=d},
lvV:function lvV(d){this.a=d},
lvW:function lvW(d){this.a=d},
lvx:function lvx(){},
lv2:function lv2(d){this.a=d},
lsR:function lsR(d,e){this.a=d
this.b=e},
lv3:function lv3(d){this.a=d},
lsP:function lsP(d,e){this.a=d
this.b=e},
lv4:function lv4(d){this.a=d},
lsO:function lsO(d,e){this.a=d
this.b=e},
lv5:function lv5(d){this.a=d},
lsN:function lsN(d,e){this.a=d
this.b=e},
lv6:function lv6(d){this.a=d},
lv7:function lv7(d){this.a=d},
lsM:function lsM(d,e){this.a=d
this.b=e},
lv9:function lv9(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aTI:function aTI(d,e){this.c=d
this.a=e},
c_t:function c_t(){this.d=$
this.c=this.a=null},
iMh:function iMh(d){this.a=d},
iLS:function iLS(d){this.a=d},
iLn:function iLn(d,e){this.a=d
this.b=e},
iLT:function iLT(d){this.a=d},
iLm:function iLm(d,e){this.a=d
this.b=e},
iLU:function iLU(d){this.a=d},
iLl:function iLl(d,e){this.a=d
this.b=e},
lMU:function lMU(d){this.a=d},
lLR:function lLR(d){this.a=d},
lKX:function lKX(){},
lKY:function lKY(d){this.a=d},
lKZ:function lKZ(d){this.a=d},
lL_:function lL_(d,e){this.a=d
this.b=e},
lL0:function lL0(d,e){this.a=d
this.b=e},
lMi:function lMi(){},
lDX:function lDX(d){this.a=d},
lDY:function lDY(){},
lEQ:function lEQ(d,e){this.a=d
this.b=e},
lG_:function lG_(d){this.a=d},
lGt:function lGt(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lH4:function lH4(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lGT:function lGT(d){this.a=d},
lGD:function lGD(d){this.a=d},
lGV:function lGV(d){this.a=d},
lGw:function lGw(d){this.a=d},
lGU:function lGU(d){this.a=d},
lGB:function lGB(d,e,f){this.a=d
this.b=e
this.c=f},
lGC:function lGC(d){this.a=d},
lFu:function lFu(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lG0:function lG0(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lG1:function lG1(d){this.a=d},
lG2:function lG2(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lJ1:function lJ1(d,e){this.a=d
this.b=e},
lIN:function lIN(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lEo:function lEo(d,e){this.a=d
this.b=e},
lEn:function lEn(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dEN:function dEN(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jdN:function jdN(){},
dAy:function dAy(d,e,f){this.c=d
this.d=e
this.a=f},
j6C:function j6C(d,e){this.a=d
this.b=e},
br5:function br5(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZK:function lZK(){},
lZp:function lZp(d){this.a=d},
lYR:function lYR(d){this.a=d},
lYT:function lYT(d){this.a=d},
lYU:function lYU(d){this.a=d},
m_n:function m_n(d,e){this.a=d
this.b=e},
lY0:function lY0(d){this.a=d},
lXp:function lXp(d){this.a=d},
lXs:function lXs(d){this.a=d},
lXq:function lXq(d){this.a=d},
lXr:function lXr(d){this.a=d},
lWL:function lWL(d){this.a=d},
m_K:function m_K(d){this.a=d},
bQB:function bQB(d,e){this.c=d
this.a=e},
edb:function edb(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kNa:function kNa(d){this.a=d},
kNb:function kNb(d){this.a=d},
kNc:function kNc(d){this.a=d},
kN8:function kN8(d){this.a=d},
kN9:function kN9(d){this.a=d},
kN7:function kN7(d,e){this.a=d
this.b=e},
kN6:function kN6(d){this.a=d},
kN5:function kN5(d){this.a=d},
mbq:function mbq(d){this.a=d},
clh:function clh(d,e){this.c=d
this.a=e},
atF(d,e,f,g,h){return new D.O5(d,h,e,g,f,null)},
naf(d,e,f,g,h,i,j){return new D.So(g,i,j,d,h,!0,e,null,null,f,null)}},L,D,N,A5,Az,AA,AB,E,Q,AC,M,AD,S,Y,AE,A6,H,AF,AG,A7,A8,AH,AI,T,A9,AJ,Aa,Z,AK,AL,AM,AN,AO,Ab,Ac,Ad,AP,O,U,R,AQ,AR,AS,AT,AU,Ae,AV,Af,AW,Ag,AX,AY,K,F,I,AZ,B_,B0,B1,Ah,B2,B3,B4,B5,B6,Ai,B7,B8,B9,Ba,Bb,Bc,Bd,Be,A_,A0,Bf,Bg,Bh,Bi,Bj,W,X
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
Ax=c[1025]
Ay=c[738]
A=a.updateHolder(c[41],A)
L=c[1112]
D=c[68]
N=c[755]
A5=c[1113]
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
A6=c[331]
H=c[986]
AF=c[517]
AG=c[651]
A7=c[352]
A8=c[456]
AH=c[600]
AI=c[505]
T=c[220]
A9=c[992]
AJ=c[284]
Aa=c[178]
Z=c[210]
AK=c[1021]
AL=c[692]
AM=c[1018]
AN=c[355]
AO=c[1019]
Ab=c[1020]
Ac=c[1003]
Ad=c[1015]
AP=c[749]
O=c[347]
U=c[330]
R=c[372]
AQ=c[1017]
AR=c[995]
AS=c[994]
AT=c[384]
AU=c[996]
Ae=c[254]
AV=c[1012]
Af=c[894]
AW=c[624]
Ag=c[308]
AX=c[460]
AY=c[209]
K=c[364]
F=c[359]
I=c[381]
AZ=c[275]
B_=c[236]
B0=c[228]
B1=c[1016]
Ah=c[201]
B2=c[335]
B3=c[1006]
B4=c[513]
B5=c[320]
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
A.cXa.prototype={
seI(d){var x=this
if(d.i(0,x.bW))return
x.bW=d
x.cI=new A.bqN(d,null)
x.bN()},
sfl(d){if(d===this.bP)return
this.bP=d
this.bN()},
sv2(d){if(d.i(0,this.cf))return
this.cf=d
this.bN()},
aX(d){this.cI=new A.bqN(this.bW,null)
this.bs6(d)},
az(){this.cI=null
this.bs7()},
m(){this.cI=null
this.kE()},
J(d,e){var x,w=this,v=w.A$
if(v==null||!v.dy.w)return
x=new A.hat(w,d,e,w.blH())
switch(w.bP.a){case 0:x.$0()
v=w.A$
v.toString
d.eZ(v,e)
break
case 1:d.eZ(v,e)
x.$0()
break}}}
A.cXo.prototype={
gmB(){var x=this.A$
if(x!=null)return x.gmB()
return F.iO.prototype.gmB.call(this)},
eR(d){if(!(d.b instanceof F.F2))d.b=new F.F2(C.L)},
bB(){var x=this,w=x.A$
w.toString
w.bn(y.cN.a(B.P.prototype.ga6.call(x)),!0)
x.dy=x.A$.dy},
J(d,e){var x=this.A$
if(x!=null)d.eZ(x,e)},
Ji(d,e,f){var x=this.A$
return x!=null&&x.dy.r>0&&x.aeS(d,e,f)},
iM(d,e){var x=d.b
x.toString
y.v.a(x).a_i(e)}}
A.ccp.prototype={
aX(d){var x
this.dM(d)
x=this.A$
if(x!=null)x.aX(d)},
az(){this.dN()
var x=this.A$
if(x!=null)x.az()}}
A.cCO.prototype={
aK(d){var x=new A.cXa(this.e,C.S,B.Qk(d,null),null,B.aT())
x.aJ()
x.sbq(null)
return x},
b_(d,e){e.seI(this.e)
e.sfl(C.S)
e.sv2(B.Qk(d,null))}}
A.bZI.prototype={
p(){return new A.bZY()}}
A.bZY.prototype={
gec(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.gec(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
cid(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return D.atK(C.aC,Ap.x9,v,N.FM,B.d(new E.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=D.bH(u)
if(x==null)x=$.bF()
u=w.a
return new Q.qI(u.c.a.c,u.d,new A.iDA(x),new A.iDB(w),M.lt,v)},
b5J(){return new AY.t6(new A.iEa(this),new A.iEc(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJf(this,d),null,this.a.c.a.c,null)}}
A.bXd.prototype={
h(d){var x,w=this,v=null,u=B.d(w.d,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gR()
t=(t==null?C.w:t).Z(1)>=1.6?B.d(w.c.fN(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gR()
x=(x==null?C.w:x).Z(1)>=1.6?v:B.d(w.c.fN(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return D.zt(!1,v,new A.ihw(w,d),!1,v,v,t,u,v,x)}}
A.ckL.prototype={
wi(d){return new A.bqN(this,null)},
i(d,e){if(e==null)return!1
return e instanceof A.ckL&&e.a.i(0,this.a)&&e.b===this.b},
ga7(d){return B.aJ(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.bqN.prototype={
my(d,e,f){var x=f.e,w=e.a,v=e.b,u=this.b
return D.y8(d,new B.y(w,v,w+x.a,v+x.b),u.a,C.af,N.kB,u.b,C.U,1)}}
A.aTI.prototype={
p(){return new A.c_t()}}
A.c_t.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dl()
v=Q.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bv(new A.iMh(this),null,this.gc_(),null)}}
A.dEN.prototype={
h(a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=D.bH(a4)
if(a3==null)a3=$.bF()
x=a3.a
w=$.dl()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.jdN())
s=t<=0?60:C.i.a2(O.Tq(1,!0,t/60,0,0,2).d*60)
r=D.bH(a4)
r=D.iU(x,(r==null?$.bF():r).d.a.d)
q=this.c
p=a3.b.r
o=B.d(q.aW(s),a2,a2,a2,a2,a2,a2,a2,a2,a2,p.u(x.dx),a2,a2,a2,a2,a2)
n=y.p
m=B.a([],n)
for(u=G.a_(u,0,y.bL),l=J.O(u.a),u=u.b,k=new G.a0(l,u),j=y.O,i=this.e;k.B();){h=k.c
h=h>=0?new B.v(u+h,l.gF()):B.M(B.Z())
g=h.a
f=h.b
h=B.U(B.an(v),B.av(v),B.aF(v)+g,0,0,0,0)
h=q.gcr()[B.b5(h)-1]
e=q.aW(f)
d=""+g
a0=B.U(B.an(v),B.av(v),B.aF(v)+g,0,0,0,0)
a0=a0.a===w.a&&a0.b===w.b&&a0.c===w.c
if(i){a1=B.U(B.an(v),B.av(v),B.aF(v)+g,0,0,0,0)
a1=(q.a===H.ao?H.cd[B.b5(a1)-1]:q.gcr()[B.b5(a1)-1])[0]}else{a1=B.U(B.an(v),B.av(v),B.aF(v)+g,0,0,0,0)
a1=q.a===H.ao?H.cd[B.b5(a1)-1]:q.gcr()[B.b5(a1)-1]}d=B.h(B.a([new F.bn(1,C.a8,new A.dAy(f/s,a0,new G.aw("today-day-slot-"+d,j)),a2),new B.N(a1,a2,p,a2,a2,a2,a2,a2,a2,a2,1,a2,a2,a2,a2,a2,new G.aw("today-day-label-"+d,j))],n),C.h,a2,C.b,C.j,4,C.c)
m.push(new F.bn(1,C.a8,new B.dh(new B.fZ(a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,h+", "+e,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2,a2,a2,a2),!1,!1,a2,!0,!1,d,a2),a2))}return new D.fL(r,new B.n(A1.nh,B.h(B.a([o,F.R(new B.ad(new B.ah(a2,a2,new B.c6(new B.at(x.x,1,C.O,-1),C.p,C.p,C.p),a2,a2,a2,a2,C.V),C.S,F.C(m,C.k,a2,C.b,C.j,0,a2,a2),A_.AG),1)],n),C.k,a2,C.b,C.j,3,C.c),a2),M.iM)}}
A.dAy.prototype={
h(d){var x=D.bH(d)
return new G.a5(new A.j6C(this,(x==null?$.bF():x).a),null)}}
A.br5.prototype={
gfi(){var x=this.d
return x===$?this.d=AC.zI(new A.lZK()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
cH(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cH=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghS())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(D.n0p(new A.lZp(r),p,y.y),$async$cH)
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
return B.aq($async$cH,w)},
bv(d){return this.bm5(d)},
bm5(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cH(),$async$bv)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fh(null)
x=6
return B.ae($.aE.gpl(),$async$bv)
case 6:case 5:if(u.c!=null)u.a.c.fd(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bv,w)},
dt(d){return this.cGw(d)},
cGw(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cH(),$async$dt)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fh(d)
return B.ap(null,w)}})
return B.aq($async$dt,w)},
hl(){var x,w=this,v=null,u=w.a.c
if(u.f){u=u.as
u=(u==null?v:u.ghS())===!0&&w.a.c.jz()}else u=!1
if(u){AE.wp()
u=w.gfi()
x=w.c
x.toString
u=$.aE.CW$.x.v(0,u.c)
if(u==null)u=x
D.n0t(u,B.d(new E.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v,v)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fd(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
i5(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new E.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.M)
for(v=0;v<4;++v){u=H.bJ[v]
t=new E.e(q.a.c.b.b)
s=u.a
w.push(new D.aty(new B.N([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new A.m_n(q,u),new B.c4(A3.rq[s],p,p,p,p,p,p,p,p,p,p,p,p,p),p))}t=B.d(new E.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cJ7(B.b6(P.fG,p,p,p,p,p,p,p,p,p,p,p,p,p),t,A.nPi(q),p))
t=B.d(new E.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cJ7(B.b6(AQ.ow,p,p,p,p,p,p,p,p,p,p,p,p,p),t,q.gip(),p))
t=q.a.c
if(t.as!=null){t=B.d(new E.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=q.c
s.toString
r=S.et()
w.push(D.cJ7(p,t,q.gi9(),Y.id(s,new B.cG(C.cT,!S.et(),!1,!1,r,C.aO),!0)))}D.o3p(x,w,o)},
giB(){var x,w=new E.e(this.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=S.et()
return D.Gn(L.dCZ,null,this.gkT(),null,w+"  "+Y.id(v,new B.cG(C.f8,!S.et(),!1,!1,x,C.aO),!0))},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new E.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new E.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=D.atK(B.a([D.kM(B.d(O.T(v).ghP(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.gdU())],y.p),t,x,N.a91,w)
s=w
break
case 0:s=new E.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(L.ejT)
s=B.J(t,t,t,D.Gp(x,t,t,t),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bv(new A.lY0(this),null,this.a.c,null)},
aGk(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.kz(7,g)
for(x=0;x<7;++x)f[x]=B.U(B.an(d),B.av(d),B.aF(d)+x,0,0,0,0)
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
o=B.a([new D.D4(r,q,(p==null?$.bF():p).a.cy)],y.F)
v=B.a([],v)
for(g=G.a_(f,0,g),r=J.O(g.a),g=g.b,q=new G.a0(r,g);q.B();){p=q.c
p=p>=0?new B.v(g+p,r.gF()):B.M(B.Z())
n=m.a.c.b.b
v.push(new E.e(n).gcr()[B.b5(p.b)-1]+" "+new E.e(n).aW(w[p.a]))}g=m.c
g.toString
g=B.S(g,C.z)
g=g==null?l:g.gR()
g=C.i.G((g==null?C.w:g).Z(12)/12,1,1.6)
r=m.a.c.b.b
q=new E.e(r).j(k,j,i,h)
r=C.d.aC(v,new E.e(r).j(", ","\u060c ","\u3001",", "))
return B.J(l,l,l,new B.a6(!0,D.nxX(155*g,u,new E.e(m.a.c.b.b).j(k,j,i,h),o,new At.r7("","",l,new A.m_K(m))),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,q,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,r)}}
A.bQB.prototype={
p(){return new A.edb(new B.al(null,y.bq))}}
A.edb.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=Q.uy(x,v.a.c,$.o94())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.kNa(this),null,this.gfw().b,null)}}
A.clh.prototype={
p(){var x=null,w=y.z
return new A.br5(new F.cC(I.bv,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","A(ha)","YF(c)","a5()","eH(c,D)","fg(c)","~()","bX<~>()","atJ()","ka<l>(c,D)","YI<~>(b(c))","O5(c)","atD(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","LX(c)","~(en)","yo(c,D)","b8(c,cC,~()?)","a49(c,~(),A)","O7(c)","~(el)","~(ek)","hu(c,D)","hu(c)","k9<a8?>(c,b?)","a5(c,b?)","aTI(c)","~(eS)","~(ef)","ho(c,b?)","O7(c,iF<aX>)","b(O7)","v_(c,jR)","~(bV)","atO(c,e0)","Eo(c,bV,Y<V>)","D3(c,Y<V>,b?)","l(r,ff)","a4d(b)","b(c,dU,hL)","b(c,hH)","l(r,l,ff)","atw(c,b?)","BK(dB)","~(Go)"])
A.hat.prototype={
$0(){var x,w,v,u=this,t=u.a,s=t.cI
s.toString
x=u.d
w=x.a
v=x.b
return s.my(u.b.gef(),u.c.av(0,new B.p(w,v)),t.cf.Mr(new B.E(x.c-w,x.d-v)))},
$S:0}
A.iDA.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.e,C.a1,x,x,x,x)},
$S:59}
A.iDB.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.aW(t[5],u)
x=t[2]
w=x==="maya"?K.cf:K.eZ
x=v.cW(x)
v=t[0]
return D.oj5(null,e.c,x,w,t[3],u,v)},
$S:z+12}
A.iEa.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEc.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(D.bEP(e,!0,x,x,x,x,x,x,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,x,x,x,!1,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x),1),D.Gn(Ax.qc,x,f,x,new E.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+16}
A.iJf.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iIT(x,v,this.b),null,v,null)},
$S:11}
A.iIT.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jG(a6.b.a),a8=a5.a.c.a.c.x===H.h7,a9=B.a2(this.c,C.ab,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.jl(new E.e(a5.a.c.a.c.b.b)):C.dE,b2=a5.a,b3=b2.c,b4=D.b49(C.aC,a5.giv(),B.d(new E.e(b3.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h))
if(a8){b3=a9?h:a5.b5J()
x=b3
b3=b2
b2=x}else{b2=b3.c
b2.toString
b3=S.et()
b3=Y.id(b2,new B.cG(C.cT,!S.et(),!1,!1,b3,C.aO),!0)
b2=a6.ghS()?a5.a.c.gi9():h
w=a5.a
b3=D.naj(D.O_(!1,B.d(new E.e(w.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),L.dCw,h,b2),b3)
b2=b3
b3=w}b3=b3.c.a.c
w=b3.x
b3=b3.b.b
v=y.p
b3=B.a([D.nah(new A.iFr(a5),w.a,B.a([B.d(new E.e(b3).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new E.e(b3).pH(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.cid()],v)
if(a9)a6.push(a5.b5J())
C.d.D(b3,a6)}else{w=D.fr4(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,N.KZ)
u=new E.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=D.bEP(a5.gec(),!0,h,b1.v(0,"title"),h,h,h,h,h,h,h,u,1,h,new A.iFs(a5,a6),h,h,!1,h,h,h)
t=new E.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=D.nai(a5.giP(),h,h,t,7,3,new A.iFu(a5,a6))
s=new E.e(a5.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=D.ny1($.dl(),b1.v(0,"due"),r,s,q,a6.gqF(),b0.f)
s=D.atB(new E.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),!0)
r=C.q.G(b0.r,5,480)
p=a5.a.c.a.c.b.b
r=B.a([s,new B.a7(C.F,h,h,D.nyb(new E.e(p).ga2b(),480,5,new A.iFv(a6,b0),new E.e(p).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),5,r),h)],v)
o=b1.v(0,"estimate")
if(o!=null)r.push(D.bE4(h,o,h,h))
s=B.h(r,C.k,h,C.b,C.j,4,C.c)
r=a5.a.c.a.c.b.b
p=D.atB(new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1),!0)
r=new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.P)
for(m=y.C,l=0;l<3;++l){k=M.j3[l]
j=new E.e(a5.a.c.a.c.b.b)
n.push(new D.Eq(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=B.h(B.a([p,D.nae(!0,new A.iFw(a6,b0),n,b0.w,r,y.W)],v),C.k,h,C.b,C.j,6,C.c)
p=D.atB(new E.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),!0)
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=H.hP[l]
j=new E.e(a5.a.c.a.c.b.b)
n.push(new D.a43(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iFx(a6,i),h))}p=B.h(B.a([p,Ag.i3(n,I.av,8,8)],v),C.v,h,C.b,C.j,6,C.c)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([D.zt(!1,h,h,!1,h,h,h,B.d(new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),D.nxY(new A.iFy(a6,b0),new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),D.zt(!1,h,h,!1,h,h,h,B.d(new E.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),D.nyd(new A.iFz(a6,b0),new E.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.bXd(new E.e(m),new E.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new A.iFA(a6),h))}C.d.D(b3,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a5(new A.iFB(a5,b0,b1,a6),h),q,s,r,p,D.Gp(n,0,h,h)],v))}return F.pL(!1,A.atF(B.h(b3,C.k,h,C.b,C.j,18,C.c),b2,!1,!0,b4),new A.iFC(a5),y.X)},
$S:z+23}
A.iFC.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iFr.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=Bd.ln[d]
x.W()
return null},
$S:2}
A.iFs.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iFu.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iFB.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=B.a2(d,C.ab,y.w).w,k=e.b
if(k>=600){x=B.S(d,C.z)
x=x==null?m:x.gR()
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
t=D.naa(l.a.c.a.c.gkX(),r.v(0,"project"),m,x,new A.iEM(q,v),t,!0,v.d,p)
x=l.a.c.a.c.b.b
o=new E.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=new E.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(H.bT[s].a)
return F.bc(I.K,B.a([new B.u(k,m,t,m),new B.u(k,m,D.naa(l.a.c.a.c.gkU(),r.v(0,"assignee"),x,o,new A.iEN(q,v),u,!0,v.e,p),m)],y.p),I.av,C.y,I.K,16,16,m)},
$S:z+4}
A.iEM.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iEN.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.iFv.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:2}
A.iFw.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d)
x.W()
return null},
$S:z+14}
A.iFx.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iFy.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:22}
A.iFz.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iFA.prototype={
$1(d){var x=this.a
x.b=x.b.oD(d)
x.W()
return null},
$S:2}
A.ihw.prototype={
$0(){return this.bla()},
bla(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new D.Go(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(D.ewC(new A.ih9(t,s),r,null,B.d(s.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),y.D),$async$$0)
case 2:u=e
if(u!=null&&r.e!=null)s.f.$1(u.a*60+u.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.ih9.prototype={
$1(d){return new Ae.fg(new A.ih1(this.a,this.b),null)},
$S:z+5}
A.ih1.prototype={
$2(d,e){var x=null,w=this.a,v=this.b
return B.h(B.a([D.nyh(1,new A.igM(w,e),v.d,w.a),D.O_(!1,B.d(v.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.igN(w,d))],y.p),C.h,x,C.b,C.f,16,C.c)},
$S:121}
A.igM.prototype={
$1(d){return this.b.$1(new A.igL(this.a,d))},
$S:z+43}
A.igL.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.igN.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.keO.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aW(C.i.a2(d))},
$S:4}
A.lkJ.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.lkI.prototype={
$1(d){return A.nje(new A.lkx(this.a))},
$S:103}
A.lkx.prototype={
$1(d){var x=this.a
return new B.bv(new A.lki(x),null,x.a.c,null)},
$S:136}
A.lki.prototype={
$2(d,e){return new G.a5(new A.lk3(this.a),null)},
$S:z+24}
A.lk3.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return T.vX(new A.ljf(w,x),new A.ljh(),new A.lji(w),new A.ljj(w,x),462,new A.ljk(w),v,null,y.N)},
$S:z+9}
A.ljk.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.ljj.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oyL(x),this.b)},
$S:7}
A.ljh.prototype={
$1(d){return D.nac(d,null,y.H)},
$S:z+10}
A.ljf.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.liE(e,x),null),this.b)},
$S:88}
A.liE.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bZI(this.b,x,new G.aw(x,y.O))}return x},
$S:9}
A.lji.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=D.b49(C.aC,w,B.d(new E.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===M.ep&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new E.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.atF(A.oEK(AZ.oY(D.atK(C.aC,Aj.Lb,B.d(new E.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),N.FM,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.ldZ.prototype={
$0(){return A.nOI(this.a)},
$S:0}
A.lfs.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lhJ.prototype={
$1(d){var x=this.a.a.c
new A.lgg(d).$1(x.c)
x.W()
return null},
$S:1}
A.lgg.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lhK.prototype={
$1(d){var x,w=null,v=this.a,u=A.oya(v),t=this.b,s=t.gj_(),r=v.a
if(s===0)t=new E.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new E.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(s).dI(t.gj_())+")"}u=D.kM(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),L.dCm,!1,w,u)
t=v.a.c
s=t.e
t=t.b.b
x=[u,D.kM(B.d(s?new E.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,!1,w,new A.lgf(v))]
return Aa.tq(C.d.gai(x),w,w,6,C.d.gb5(x),8)},
$S:z+13}
A.lgf.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.lhL.prototype={
$1(d){var x=this.a.a.c
new A.lge().$1(x.c)
x.W()
return null},
$S:3}
A.lge.prototype={
$1(d){return d.a=M.fl},
$S:z+0}
A.lhM.prototype={
$1(d){var x=this.a.a.c
new A.lgd(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lgd.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lhN.prototype={
$1(d){var x=this.a.a.c
new A.lgb(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lgb.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lhO.prototype={
$0(){return this.a},
$S:z+8}
A.lhQ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=(e.b-1080)/2,n=q.a
if(o>n)n=o
x=q.b
w=x.c
w.toString
w=Ba.LK(w)
v=B.aL(q.d,y.l)
u=q.e
t=u.length
if(t===0)v.push(q.f)
else v.push(D.b42(B.d(new E.e(x.a.c.b.b).oi(t),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)))
v=B.h(v,C.k,p,C.b,C.j,12,C.c)
t=q.r
s=x.c
s.toString
s=B.S(s,C.jj)
s=s==null?p:s.as
r=y.p
return B5.t7(0,p,C.m,p,C.u,p,I.h5,p,p,p,!1,p,C.x,!1,B.a([new F.Ch(new B.K(n,24,n,32+w+q.c.r.d),new B6.LW(B.a([new Bg.ob(v,p),new A.cCO(new A.ckL(t,s===!0),Bh.Je(new A.lga(u,q.w,t,x),u.length,p),p)],r),p),p)],r))},
$S:z+15}
A.lga.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a,r=s[e],q=e===0?u.b:C.as
q=AD.Bu(e===s.length-1?u.b:C.as,q)
x=u.c.d
w=B.dj(t,t,x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,!0,t,t,t,t,t,t,t,t)
v=B.a([],y.p)
if(e>0)v.push(L.cBz)
v.push(A.oxy(u.d,s[e]))
return new B.fV(q,t,C.au,B.bs(F.bo(B.h(v,C.k,t,C.b,C.f,0,C.c),t,t,t,t,w,t,t,t),new B.ba(t,t,t,t,t,x,t,t,t)),new G.aw("task-well-row-"+r.a,y.O))},
$S:1237}
A.l8n.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l8o.prototype={
$0(){var x=this.a,w=this.b
return A.bpB(x,w,new A.l81(x,w,this.c))},
$S:0}
A.l81.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.l8p.prototype={
$0(){return A.nOw(this.a,this.b)},
$S:0}
A.l7d.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.l7f.prototype={
$1(d){return d.y},
$S:z+1}
A.l7g.prototype={
$0(){var x=this.a,w=this.b
return A.bpB(x,w,new A.l6Y(x,w,this.c))},
$S:0}
A.l6Y.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l7h.prototype={
$0(){return A.eiJ(this.a,this.b)},
$S:0}
A.l7i.prototype={
$0(){return A.nOw(this.a,this.b)},
$S:0}
A.l91.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.Gn(L.dCe,null,e,null,w+(x===H.ao?"\u060c ":" \xb7 ")+this.b)},
$S:z+17}
A.lfd.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oG(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
D.n0t(u,B.d(new E.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new E.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lf1(w,v))},
$S:0}
A.lf1.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.leD.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bh[w]
t.push(new D.D3(new B.N(E.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,u,u,new A.les(d,v),!1,u,!1,u,u))}return D.Gp(t,u,u,u)},
$S:z+18}
A.les.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.leE.prototype={
$0(){return this.a.a.c.ov(this.b,this.c)},
$S:0}
A.ldF.prototype={
$0(){return A.l9y(this.a)},
$S:10}
A.lc4.prototype={
$1(d){return new Ae.fg(new A.lbF(this.a,this.b),null)},
$S:z+5}
A.lbF.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lbc(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.j,12,C.c)},
$S:121}
A.lbc.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new E.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.j)
for(q=y._,p=0;p<3;++p){o=M.iV[p]
n=new E.e(x.a.c.b.b)
r.push(new D.ry(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=D.b44(r,u,new A.lax(t,q),s,y.A)
u=new E.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Y)
for(m=y.f,p=0;p<3;++p){o=M.iZ[p]
l=new E.e(x.a.c.b.b)
n.push(new D.ry(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=D.b44(n,u,new A.lay(t,q),r,y.B)
r=new E.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=D.na9(j,j,l.gkX(),r,new A.laz(t,q),m,j,t.c,k)
l=new E.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bT[p].a)
return F.bc(I.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,D.na9(j,j,x.a.c.gkU(),l,new A.laA(t,q),n,j,t.d,k),j)],y.p),I.av,C.y,I.K,16,24,j)},
$S:z+4}
A.lax.prototype={
$1(d){return this.b.$1(new A.l9N(this.a,d))},
$S:z+19}
A.l9N.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lay.prototype={
$1(d){return this.b.$1(new A.l9M(this.a,d))},
$S:z+20}
A.l9M.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.laz.prototype={
$1(d){return this.b.$1(new A.l9L(this.a,d))},
$S:17}
A.l9L.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.laA.prototype={
$1(d){return this.b.$1(new A.l9K(this.a,d))},
$S:17}
A.l9K.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lc3.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.Mo(new E.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.lbG(x,d)),new B.Mo(new E.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.lbH(this.a,x,d))],y.L)},
$S:480}
A.lbG.prototype={
$0(){A.nOI(this.a)
this.b.$0()},
$S:0}
A.lbH.prototype={
$0(){var x=this.b.a.c
new A.lbd(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbd.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m2L.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+21}
A.maK.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+22}
A.maI.prototype={
$1(d){var x,w,v,u=null,t=this.a.$1(new A.mae(d,this.b)),s=B.a([],y.p),r=J.cv(t)
if(r.gf6(t)){x=r.gb5(t).b
s.push(D.O_(!1,B.d(r.gb5(t).a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,x))}for(r=r.gC3(t),r=B.fm(r,1,u,r.$ti.l("cp.E")),x=r.$ti,r=new B.df(r,r.gaf(0),x.l("df<cp.E>")),x=x.l("cp.E");r.B();){w=r.d
if(w==null)w=x.a(w)
v=w.b
s.push(new D.Gl(new B.N(w.a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),v,u,!1,u,!1,N.a9_,u))}return B.h(s,C.k,u,C.b,C.f,8,C.c)},
$S:184}
A.mae.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maL.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.mac(d,r.e))
if(o==null)o=Am.X6
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=F.a3(r.c.$1(d),C.m,q,C.u,q,q,q,q,q,q,!1,C.x)
w=B.a([],y.K)
for(v=J.iI(o),u=v.gC3(o),u=B.fm(u,1,q,u.$ti.l("cp.E")),t=u.$ti,u=new B.df(u,u.gaf(0),t.l("df<cp.E>")),t=t.l("cp.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.En(new B.N(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.En(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.mad(d),!1,!1))
if(v.gf6(o))w.push(new D.En(B.d(v.gb5(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb5(o).b,!0,!1))
return D.cJb(w,x,p)},
$S:z+2}
A.mac.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mad.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lwW.prototype={
$1(d){var x=this.a.a.c
x.w=A9.eL[d]
x.W()
return null},
$S:2}
A.lwF.prototype={
$0(){return new G.a5(new A.lwo(this.a,this.b,this.c),null)},
$S:z+3}
A.lwo.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.C(B.a([F.R(j,1),new B.u(280,o,A.nP9(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.nP9(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=D.bH(n)
x=(n==null?$.bF():n).b
n=i.a.c
w=n.jb(n.Q)
n=i.a.c
v=n.b.e
u=B0.vc(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gR()
t=(n==null?C.w:n).Z(1)
n=i.a.c.b.b
j=new E.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new E.e(n).gn4()
r=D.ny4(o,j,o,u.b,o,new E.e(n).ps(w,v),160*C.i.G(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new E.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),o,o,o,o,o,o,o,o,o,x.e,o,o,o,o,o),B.d(new E.e(s).aW(v),o,o,o,o,o,o,o,o,o,x.c,o,o,o,o,o),B.d(new E.e(i.a.c.b.b).oU(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.Q(r,o,o),q],l))
else s.push(F.C(B.a([r,F.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(i.aGk(i.a.c.Q))
n=A.nPi(i)
s.push(D.O_(!1,B.d(new E.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),Ad.aCo,o,n))
s=D.cJ5(B.h(s,C.k,o,C.b,C.j,12,C.c),o,AA.pb,o)
i=A.ozm(i,m)
n=m?F.C(B.a([F.R(s,2),F.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.ovs(i)
if(n==null){n=B.a([new Z.hI(A.nN5(i),150,8,o),A.nML(i)],l)
if(p!=null)n.push(p)
n.push(A.nMr(i,220))}else{j=B.aL(A.nN5(i),y.l)
if(p!=null)j.push(p)
n=B.a([new Z.hI(j,150,8,o),new Z.hI(B.a([A.nML(i),A.nMr(i,Math.max(220,n*7/12-45))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.lqu.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lqv.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=D.bH(p)
x=(p==null?$.bF():p).b.e
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=Ah.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new E.e(q.b.b).oY(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:97}
A.lqw.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lpP.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:116}
A.lpO.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.ls1.prototype={
$0(){return A.lr4(this.a)},
$S:10}
A.lrs.prototype={
$1(d){return new A.aTI(this.a.a.c,this.b)},
$S:z+25}
A.lrr.prototype={
$1(d){return B.a([new B.Mo(new E.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.lrg(this.b,d))],y.L)},
$S:481}
A.lrg.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lsb.prototype={
$0(){return A.lvL(this.a)},
$S:10}
A.lwh.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.cJb(B.a([new D.En(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lvV(d),!1,!1),new D.En(B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lvW(d),!0,!0)],y.K),x,v)},
$S:z+2}
A.lvV.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lvW.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lvx.prototype={
$1(d){return new B.n(AL.f3,d,null)},
$S:25}
A.lv2.prototype={
$1(d){var x=this.a
new A.lsR(x,d).$0()
x.W()
return null},
$S:z+26}
A.lsR.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lv3.prototype={
$1(d){var x=this.a
new A.lsP(x,d).$0()
x.W()
return null},
$S:8}
A.lsP.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lv4.prototype={
$1(d){var x=this.a
new A.lsO(x,d).$0()
x.W()
return null},
$S:z+27}
A.lsO.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lv5.prototype={
$1(d){var x=this.a
new A.lsN(x,d).$0()
x.W()
return null},
$S:3}
A.lsN.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lv6.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:z+36}
A.lv7.prototype={
$1(d){var x=this.a
new A.lsM(x,d).$0()
x.W()
return null},
$S:8}
A.lsM.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.lv9.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?F.C(B.a([F.R(B.h(B.a([v,u,t],s),C.k,w,C.b,C.j,18,C.c),2),F.R(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.h(B.a([v,r,u,t],s),C.k,w,C.b,C.j,18,C.c)},
$S:49}
A.iMh.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new E.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:E.qK(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([D.ny2($.dl(),p.v(0,"start"),m,u,o,l,q.gpB(),n),D.Gp(B.a([new A.bXd(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iLS(t),u)],k),0,u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(D.bE4(u,x,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.g)
for(m=y.o,w=0;w<3;++w){v=H.bh[w]
n.push(new D.ry(v.a,new B.N(E.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(D.b44(n,o,new A.iLT(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(D.nai(u,p.v(0,"note"),q,s,5,2,new A.iLU(t)))
return B.h(k,C.k,u,C.b,C.j,12,C.c)},
$S:87}
A.iLS.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLn(x,d).$0()
w.W()
return null},
$S:2}
A.iLn.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iLT.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLm(x,d).$0()
w.W()
return null},
$S:1}
A.iLm.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iLU.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLl(x,d).$0()
w.W()
return null},
$S:1}
A.iLl.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lMU.prototype={
$0(){return new G.a5(new A.lLR(this.a),null)},
$S:z+3}
A.lLR.prototype={
$2(b8,b9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5=null,b6=b9.b,b7=B.S(b8,C.z)
b7=b7==null?b5:b7.gR()
x=b6>=590*(b7==null?C.w:b7).Z(1)
b7=B.S(b8,C.z)
b7=b7==null?b5:b7.gR()
w=32*C.i.G((b7==null?C.w:b7).Z(1),1,1.25)
b7=B.S(b8,C.z)
b7=b7==null?b5:b7.gR()
v=(b7==null?C.w:b7).Z(1)
if(x)b6=(b6-24)/2
if(v>=1.5||b6/v<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c\xa0":"\xa0\xb7\xa0"
b7=this.a
t=b7.a.c.gnN()
s=new E.e(b7.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(D.zt(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.oBr(b7,t[o]))
p=b7.a.c.b.b
m=B.d(new E.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5)
p=n===0?b5:new E.e(p).nY(new B.aU(t,new A.lKX(),B.aM(t).l("aU<1>")).gaf(0),t.length)
p=p==null?b5:B.d(p,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5)
q.push(D.zt(!1,AS.TG,new A.lKY(b7),!1,b5,b5,p,m,b5,b5))
l=D.Gp(q,52,s,AR.ik)
k=b7.a.c.gnZ()
s=new E.e(b7.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(k.length===0)q.push(D.zt(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=G.a_(k,0,y.a5),n=J.O(p.a),p=p.b,m=new G.a0(n,p),j=y.w,i=y.O,h=y.bw;m.B();){g=m.c
g=g>=0?new B.v(p+g,n.gF()):B.M(B.Z())
f=g.a
e=g.b
g=k.length
d=b7.c.q(h)
d=d==null?b5:d.w.c
a0=(d==null?$.bF():d).a
d=f>0?a0.x:C.E
g=f+1<g?a0.x:C.E
g=B.h(B.a([new F.bn(1,C.a8,new B.aA(d,!0,C.bw,b5),b5),new F.bn(1,C.a8,new B.aA(g,!0,C.bw,b5),b5)],r),C.h,b5,C.b,C.j,0,C.c)
d=D.op(a0,b5).ad1(0.12,0)
a1=b7.a.c.b.b
a2=e.a
a3=E.aW(a2[3],a1)
a1=new E.e(a1).nM(e)
a4=b7.c
a4.toString
a4=B.a2(a4,C.z,j)
a4=a4==null?b5:a4.w
a4=a4==null?b5:a4.gR()
if((a4==null?C.w:a4).Z(1)>=1.5)a4="\n"
else a4=b7.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new B.ac(C.N,b5,C.a0,C.m,B.a([new B.dk(27,0,b5,0,2,b5,g,b5),new D.D3(new B.N(a3,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(a1+a4+b7.a.c.c4(a2[4]),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.u(13,13,new D.fL(d,b5,b5),new G.aw("today-blocks-lead-"+f,i)),b5,b5,b5,!1,b5,!1,b5,b5)],r),b5))}q.push(D.zt(!1,L.dDt,new A.lKZ(b7),!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
a5=D.Gp(q,52,s,A0.nx)
a6=b7.a.c.gmJ()
s=new E.e(b7.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a6.length===0)q.push(D.zt(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=a6.length,o=0;o<a6.length;a6.length===p||(0,B.H)(a6),++o){a7=a6[o]
n=b7.a.c.b.b
m=E.aW(a7.b,n)
n=new E.e(n).gcr()[B.b5(a7.f)-1]
g=b7.c
g.toString
g=B.a2(g,C.z,j)
g=g==null?b5:g.w
g=g==null?b5:g.gR()
if((g==null?C.w:g).Z(1)>=1.5)g="\n"
else g=b7.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new D.D3(new B.N(m,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(n+g+b7.a.c.c4(a7.d),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.c4(AU.qa,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,new G.aw("today-later-lead-"+a7.a,i)),b5,b5,new A.lL_(b7,a7),!1,b5,!1,b5,b5))}a8=D.Gp(q,52,s,A0.nz)
s=new E.e(b7.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(p=y.x,o=0;o<5;++o){a9=H.bT[o]
n=a9.a
m=a9.b
j=E.aW(m,b7.a.c.b.b)
g=b7.c.q(h)
g=g==null?b5:g.w.c
g=W.ep(b5,b5,b5,b5,b5,b5,b5,b5,new B.aH((g==null?$.bF():g).a.db,p),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,X.aS,b5,b5)
d=b7.a.c
m=E.aW(m,d.b.b)
b0=d.jk(n)
A:{if(b0!=null){d=b7.a.c.b.b
d=E.aW(b0.b,d)
break A}d=new E.e(b7.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new D.D3(new B.N(m,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(d,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.a6(!0,new B.u(24,24,new Bb.GK(C.J,w,w,w,w,Bc.eE,new D.Em(j,b5,w,g,new G.aw("today-team-lead-"+n,i)),b5),b5),b5),b5,b5,b5,!1,b5,!1,b5,b5))}b1=D.Gp(q,52,s,A0.m8)
s=b7.a.c.jw(H.iQ)
b2=Q.lm(new A.lL0(b7,u),b7.a.c.a.e.$0(),s,y.k)
s=new A.lMi()
b3=new G.co(A.oBZ(b7),b7.w)
b4=new G.co(A.oCk(b7),b7.y)
q=b7.a.c.b.b
p=$.dl()
n=new E.e(q).gcr()[B.b5(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new E.e(q).hH(p)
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
if(x)C.d.D(q,B.a([U.lT(b5,B.a([new U.fu(b5,b5,B.a([b3,C.an,b4],r))],y.S),A_.nX,R.dC,R.fD),A.oBi(b7,l,b1,t.length!==0),F.C(B.a([F.R(s.$1(B.a([a5,a8],r)),1),F.R(b2,1)],r),C.v,b5,C.b,C.j,24,b5,b5)],r))
else C.d.D(q,B.a([b3,b4,B.iy(l,b7.x,b5,b5),a5,b1,b2,a8],r))
return s.$1(q)},
$S:9}
A.lKX.prototype={
$1(d){return d.y},
$S:z+1}
A.lKY.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lKZ.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lL_.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lL0.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new E.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(D.zt(!1,k,k,!1,k,k,k,B.d(new E.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a_(j.a.c.z.a[0],0,y.b0),w=J.O(x.a),x=x.b,v=new G.a0(w,x),u=y.O,t=this.b,s=e.b;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Z())
q=r.b
p=q.a
switch(p[1].a){case 0:o=P.cW
break
case 1:o=AP.lG
break
case 2:o=Al.zc
break
case 3:o=Ai.kC
break
default:o=k}n=j.a.c
n=new E.e(n.b.b).l3(q,n.cW(p[3]))
m=j.a.c.b.b
l=E.aW(p[4],m)
p=p[0]
s.toString
p=new E.e(m).oR(p,s)
h.push(new D.D3(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(l+t+B.jF(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c4(o,18,k,k,k,k,k,k,k,k,k,k,k,new G.aw("today-feed-lead-"+r.a,u)),k,k,k,!1,k,!1,k,k))}return D.Gp(h,52,i,Bf.pL)},
$S:z+29}
A.lMi.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lDX.prototype={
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
for(v=G.a_(d.d,0,y.l),u=J.O(v.a),v=v.b,t=new G.a0(u,v),s=d.r;t.B();){r=t.c
r=r>=0?new B.v(v+r,u.gF()):B.M(B.Z())
q=B.a([],n)
if(r.a>0)q.push(new D.YG(s==null?52:s,2,p))
q.push(r.b)
C.d.D(w,q)}return new D.fL(x,new B.fV(o,p,C.au,B.h(w,C.k,p,C.cU,C.f,0,C.c),p),d.a)},
$S:z+30}
A.lDY.prototype={
$3$level(d,e,f){var x=f?R.fD:R.m5
return U.lT(null,B.a([new U.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A_.nX,R.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:174}
A.lEQ.prototype={
$2(d,e){var x=y.be
return new D.v_(this.a,Av.F_(C.J,new B.aI(this.b,null),null,new B.bh(y.m.a(e.a),new B.bk(0.96,1,x),x.l("bh<bK.T>"))),null)},
$S:z+31}
A.lG_.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lGt.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new E.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new E.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.oBH(t,new A.lH4(r,t,48*C.i.G(s,1,1.6),s,v.d,v.e)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lH4.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.En(B.d(new E.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.lGT(d),!1,!1)],y.K),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new A6.bV(E.aW(t.b,s.b.b),q,q,q,q,B.a([s.c4(t.d)],v),q,!0,t.a))}x=r.f
return D.cJb(m,A6.qA(!0,j,q,new A.lGU(n),new A.lGV(n),q,q,new A.lGB(n,x,l),new A.lGC(x),l*k,q,new A.lGD(d),q,p),o)},
$S:z+2}
A.lGT.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lGD.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+32}
A.lGV.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bEP(e.a,!0,x,x,e.b,x,x,x,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,x,new A.lGw(e),B9.k3,!1,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x)},
$S:z+33}
A.lGw.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.lGU.prototype={
$1(d){var x=null
return new B.n(AF.aX,B.d(new E.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.lGB.prototype={
$3(d,e,f){var x,w,v=null,u=B.d(e.a,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
if(f.k(0,C.t)){x=this.a.a.c.b.b===H.ao?A4.aBH:A4.aBl
x=B.b6(x,v,v,this.b.cy,v,v,v,v,v,v,v,16,v,v)}else x=v
w=B.ag(y.cD)
if(f.k(0,C.t))w.E(0,C.T)
if(f.k(0,C.B))w.E(0,C.B)
return D.atC(v,!1,u,w,W.ep(v,v,v,v,v,v,v,v,v,v,v,v,new B.aH(new B.E(0,this.c),y.as),v,v,v,v,v,v,v,v,X.aS,v,v),x)},
$S:z+34}
A.lGC.prototype={
$3(d,e,f){var x=null
return B.h(B.a([e,new F.au(1,C.R,new D.fL(D.iU(this.a,12),new B.n(AT.b1,f,x),x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:125}
A.lFu.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new E.e(t).oa(s)
u=new E.e(u.a.c.b.b).oJ(x)
t=w.e
t=w.d?t.cy:t.dx
return new B.hf(B.J(v,v,v,A7.cJ(C.F,B.d(x,M.jh,v,v,v,v,v,v,v,v,w.c.a.v6(t,A2.a5,43,1.12),v,C.U,v,v,v),A8.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lG0.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.aW(x.c.b,v)}else v=new E.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jg,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:362}
A.lG1.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lG2.prototype={
$2(d,e){var x,w,v=this,u=null,t=B.b6(Ac.pj,u,u,u,u,u,u,u,u,u,u,14*C.i.G(v.a,1,1.4),u,u),s=v.b.a.c,r=s.b.b,q=D.O_(!1,B.d(new E.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),t,Ab.hG,s.gop())
t=v.c.length===0
s=t?u:v.d
x=D.kM(B.d(new E.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,Ab.i_,s)
if(v.e)w=Aa.tq(q,u,u,u,x,8)
else{t=t?u:v.d
w=D.O_(!1,B.d(new E.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),Ad.aCp,u,t)}t=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,t,v.f,u),w],y.p),C.k,u,C.cU,C.f,12,C.c)},
$S:16}
A.lJ1.prototype={
$4(d,e,f,g){var x=null,w=this.b
return new D.fL(D.iU(this.a,10),new B.n(C.dD,B.J(x,x,x,B.h(B.a([B.d(e,x,x,x,x,x,x,x,x,x,w.r,x,x,x,x,x),A7.cJ(C.F,B.d(f,x,x,x,x,x,x,x,x,x,w.c.d5(A2.a5),x,x,x,x,x),A8.aB)],y.p),C.k,x,C.cU,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),x),new G.aw("today-stat-"+d,y.O))},
$S:354}
A.lIN.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.S(d,C.z)
p=p==null?q:p.gR()
p=(p==null?C.w:p).Z(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).dI(w.gj6().length)
u=new E.e(x.a.c.b.b).aW(r.b)
w=x.a.c.b.b
t=new A.dEN(new E.e(w),r.c,e.b/p<230,q)
p=r.d
s=y.p
s=B.a([U.lT(q,B.a([new U.fu(q,q,B.a([p.$4("tasks",new E.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,p.$4("hours",new E.e(x.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],s))],y.S),Az.YL,R.dC,R.fD)],s)
if(e.d<1/0)s.push(F.R(t,1))
else{p=B.S(d,C.z)
p=p==null?q:p.gR()
s.push(new B.u(q,136*C.i.G((p==null?C.w:p).Z(1),1,1.5),t,q))}return B.h(s,C.k,q,C.b,C.j,12,C.c)},
$S:16}
A.lEo.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lEn.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=o.c
n.toString
n=D.bH(n)
x=(n==null?$.bF():n).a
n=D.iU(x,6)
w=x.dx
v=x.a===C.I?0.64:0.52
u=n.Iu(B.z(x.r,w,v))
v=q.b
o=B.d(E.aW(v.b,o.a.c.b.b),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
n=B.d(q.c,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
t=v.y
if(t)w=W.ep(p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,X.aS,p,new B.aH(B.dj(p,p,w,p,C.ki,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p),y.e))
else w=q.d?W.ep(p,p,p,p,p,p,p,p,new B.aH(x.cy,y.x),p,p,p,p,p,p,p,p,p,p,p,p,X.aS,p,A5.b4l):p
s=t||e.k(0,C.B)?1:0
r=x.k2
s=u.IA(e.k(0,C.t)?r:r.C(0),s)
return D.zt(!1,new D.ku(p,s,B.b9(t?B.b6(P.cW,p,p,x.cy,p,p,p,p,p,p,p,17,p,p):p,24,p),new G.aw("today-plan-lead-"+v.a,y.O)),p,!1,p,w,n,o,p,p)},
$S:z+35}
A.jdN.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.j6C.prototype={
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
w=new B.ad(new B.ah(u,u,s,q,u,u,u,C.V),C.S,new B.u(t,x,new D.fL(D.xB(r,w).oz(0),u,u),u),u)
s=w}return B.Q(new B.u(t,u,new D.fL(v,new B.a7(As.be,u,u,s,u),u),u),u,u)},
$S:98}
A.lZK.prototype={
$1(d){return new D.a4d(d,null)},
$S:z+37}
A.lZp.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new E.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.cJb(B.a([new D.En(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lYR(d),!1,!1),new D.En(B.d(new E.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lYT(d),!1,!0),new D.En(B.d(new E.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lYU(d),!0,!1)],y.K),u,v)},
$S:z+2}
A.lYR.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lYT.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lYU.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_n.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lY0.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.a,j=k.a.c
if(!j.f){j=j.b.b
x=B.d(new E.e(j).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.atF(D.atK(B.a([D.O_(!1,B.d(new E.e(j).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.lXp(k))],y.p),l,l,N.FM,x),l,!1,!0,l)}w=B.a2(d,C.ab,y.w).w.a.a
j=B.a([],y.d)
for(x=G.a_(B.a([new B.v(k.w,K.aG),new B.v(k.x,K.bp),new B.v(k.y,K.bp),new B.v(k.z,K.aG)],y.U),0,y.b),v=J.O(x.a),x=x.b,u=new G.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=k.a.c.b.b
j.push(new D.a4f(r.a,new E.e(t).gkh()[s].a,new E.e(t).gkh()[s].b,r.b))}x=k.a.c
v=x.CW
if(w<600)u=K.bl
else u=w<1024?K.cw:K.bM
t=x.as
q=B.a([],y.T)
for(p=0;p<4;++p){o=H.bJ[p]
n=new E.e(k.a.c.b.b)
m=o.a
q.push(new O.dU([n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][m],new B.c4(A3.rq[m],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}n=k.a.c.r.a
switch(n){case 0:m=A.oCB(k)
break
case 1:m=A.oz1(k)
break
case 2:m=A.ozZ(k)
break
case 3:m=A.ozL(k)
break
default:m=l}return D.nyi(B2.ur(B.J(l,l,l,m,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,l),new A.lXq(k),q,!1,u,l,l,new A.lXr(k),l,new A.lXs(k),n,t==null),x.gpE(),v,j)},
$S:138}
A.lXp.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(H.bj)
return null},
$S:0}
A.lXs.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lXq.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=f.b,k=l===K.bM,j=l===K.cw,i=f.a,h=i.k(0,C.Y)
l=this.a
x=l.c
x.toString
x=D.bH(x)
w=(x==null?$.bF():x).a
if(h)v=k&&w.a===C.I?w.db:w.cy
else v=w.dx
u=B.mY(e.b,new B.ba(20,m,m,m,m,v,m,m,m),m)
x=e.a
l=l.c
if(k){l.toString
l=D.bH(l)
l=(l==null?$.bF():l).b.e}else{l.toString
l=D.bH(l)
l=(l==null?$.bF():l).b.r}l=D.MJ(l.u(v),w)
t=B.d(x,m,m,m,m,m,m,m,m,m,l,k?C.W:C.a1,m,m,m,m)
if(!k)s=D.iU(w,14)
else s=h?D.ewb(w,m,12):D.bsb(w,m,1,0,12)
r=w.b.C(0)
l=h||i.k(0,C.B)||i.k(0,C.T)?s:D.tN(r,m,m,C.E,C.E,v,C.E,0,0,C.E,r,14,N.lA,m,m,m,r,0)
q=w.k2
p=l.rY(i.k(0,C.t)?q:q.C(0))
l=k?12:1
q=k?10:6
o=y.p
if(k)o=F.C(B.a([u,F.R(t,1)],o),C.h,m,C.b,C.j,12,m,m)
else{o=B.a([u],o)
if(!j)o.push(t)
o=B.h(o,C.h,m,C.b,C.f,2,C.c)}n=new B.n(AX.eJ,new D.fL(p,new B.n(new B.K(l,q,l,q),o,m),m),m)
return j?D.naj(n,x):n},
$S:z+38}
A.lXr.prototype={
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
p=p==null?m:p.gR()
if(p==null)p=C.w
x.push(C.i.ca(Ah.ks(m,new B.bP(r,m,m,C.a2,m,m,m,m,m,m,w),q,p)+18))}o=C.d.cJ(x,new A.lWL((B.a2(d,C.ab,u).w.a.a-8)/4))
l=B.a([],y.p)
for(v=e.b,t=0;t<4;++t){s=H.bJ[t]
u=o?1:x[s.a]
l.push(new F.bn(u,C.a8,v[s.a],m))}return D.bDL(G.eq(!0,new B.n(AH.pc,F.C(l,C.h,m,C.b,C.j,0,m,m),m),!0,!1,C.H,!0,!1),C.fp)}n=l===K.bM
l=n?240:68
x=n?15:8
v=n?C.F:C.J
u=this.a
r=u.c
if(n){r.toString
r=D.bH(r)
if(r==null)r=$.bF()
u=u.c
u.toString
u=D.bH(u)
if(u==null)u=$.bF()
u=B.d("Stint",m,m,m,m,m,m,m,m,m,D.MJ(r.b.c,u.a),m,m,m,m,m)}else{r.toString
u=D.bH(r)
u=B.b6(B3.r7,m,m,(u==null?$.bF():u).a.cy,m,m,m,m,m,m,m,m,m,m)}u=B.a([new B.u(m,56,new B.n(new B.af(x,0,8,0),new B.a7(v,m,m,u,m),m),m),AI.bq],y.p)
C.d.D(u,e.b)
return new B.u(l,m,D.bDL(G.eq(!0,new B.n(B4.jo,B.h(u,C.k,m,C.b,C.j,0,C.c),m),!0,!1,C.H,!0,!0),C.fq),m)},
$S:z+39}
A.lWL.prototype={
$1(d){return d<=this.a},
$S:40}
A.m_K.prototype={
$3(d,e,f){return new E.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:z+40}
A.kNa.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kNb(w),t=new A.kNc(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return D.nxW(q,new A.kN7(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kN8(u),new A.kN9(u),M.i8,s,"Stint")},
$S:z+41}
A.kNb.prototype={
$1(d){var x=this.a
return new A.clh(x.gfw(),x.e)},
$S:7}
A.kNc.prototype={
$1(d){var x=this.a,w=D.o3F(x.r,x.f,d)
if(x.c)return w.lD(Bj.hY)
return w},
$S:z+42}
A.kN8.prototype={
$1(d){return B.a([A.nje(this.a)],y.ci)},
$S:150}
A.kN9.prototype={
$1(d){return A.nje(this.a)},
$S:103}
A.kN7.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oE(!0,q)
r=this.a
x=B.az(y.c7,y.aI)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kN5(r))}e.toString
return new Q.ho(s,B.hy(Bi.Dn(new AN.hw(x,e,t),new A.kN6(r)),q),t)},
$S:z+28}
A.kN6.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kN5.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mbq.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:128};(function aliases(){var x=A.ccp.prototype
x.bs6=x.aX
x.bs7=x.az})();(function installTearOffs(){var x=a._instance_0u
x(A.bZY.prototype,"giv","cd",7)
var w
x(w=A.br5.prototype,"gi9","hl",6)
x(w,"gip","eb",7)
x(w,"gkT","i5",6)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.ccp,F.iO)
w(A.cXo,A.ccp)
w(A.cXa,A.cXo)
v(B.dR,[A.hat,A.ihw,A.igL,A.igN,A.ldZ,A.lgf,A.lhO,A.l8n,A.l8o,A.l81,A.l8p,A.l7g,A.l6Y,A.l7h,A.l7i,A.lfd,A.lf1,A.les,A.leE,A.ldF,A.l9N,A.l9M,A.l9L,A.l9K,A.lbG,A.lbH,A.mad,A.lwF,A.lqu,A.lqw,A.ls1,A.lrg,A.lsb,A.lvV,A.lvW,A.lsR,A.lsP,A.lsO,A.lsN,A.lsM,A.iLn,A.iLm,A.iLl,A.lMU,A.lKY,A.lKZ,A.lL_,A.lGt,A.lGT,A.lEo,A.lYR,A.lYT,A.lYU,A.m_n,A.lXp,A.kN6,A.kN5])
w(A.cCO,B.bb)
v(B.k,[A.bZI,A.aTI,A.bQB,A.clh])
v(B.m,[A.bZY,A.c_t,A.br5,A.edb])
v(B.dV,[A.iDA,A.iDB,A.iJf,A.iIT,A.iFC,A.iFB,A.ih1,A.lki,A.lk3,A.ljf,A.liE,A.lhQ,A.lga,A.lbF,A.lbc,A.m2L,A.lwo,A.lqv,A.lv6,A.lv9,A.iMh,A.lLR,A.lL0,A.lEQ,A.lGV,A.lG1,A.lG2,A.lIN,A.jdN,A.j6C,A.lY0,A.lXr,A.kNa,A.kN7])
v(B.d6,[A.iEa,A.iEc,A.iFr,A.iFs,A.iFu,A.iEM,A.iEN,A.iFv,A.iFw,A.iFx,A.iFy,A.iFz,A.iFA,A.ih9,A.igM,A.keO,A.lkJ,A.lkI,A.lkx,A.ljk,A.ljj,A.ljh,A.lji,A.lfs,A.lhJ,A.lgg,A.lhK,A.lhL,A.lge,A.lhM,A.lgd,A.lhN,A.lgb,A.l7d,A.l7f,A.l91,A.leD,A.lc4,A.lax,A.lay,A.laz,A.laA,A.lc3,A.lbd,A.maK,A.maI,A.mae,A.maL,A.mac,A.lwW,A.lpP,A.lpO,A.lrs,A.lrr,A.lwh,A.lvx,A.lv2,A.lv3,A.lv4,A.lv5,A.lv7,A.iLS,A.iLT,A.iLU,A.lKX,A.lMi,A.lDX,A.lDY,A.lG_,A.lH4,A.lGD,A.lGw,A.lGU,A.lGB,A.lGC,A.lFu,A.lG0,A.lJ1,A.lEn,A.lZK,A.lZp,A.lXs,A.lXq,A.lWL,A.m_K,A.kNb,A.kNc,A.kN8,A.kN9,A.mbq])
v(B.i,[A.bXd,A.dEN,A.dAy])
w(A.ckL,B.jI)
w(A.bqN,B.t5)
x(A.ccp,B.bJ)})()
B.cy(b.typeUniverse,JSON.parse('{"cXa":{"iO":[],"bJ":["iO"],"P":[],"aY":[]},"cXo":{"iO":[],"bJ":["iO"],"P":[],"aY":[]},"cCO":{"bb":[],"aV":[],"b":[]},"bZI":{"k":[],"b":[]},"aTI":{"k":[],"b":[]},"c_t":{"m":["aTI"]},"br5":{"m":["clh"]},"bQB":{"k":[],"b":[]},"clh":{"k":[],"b":[]},"bZY":{"m":["bZI"]},"bXd":{"i":[],"b":[]},"ckL":{"jI":[]},"bqN":{"t5":[]},"dEN":{"i":[],"b":[]},"dAy":{"i":[],"b":[]},"edb":{"m":["bQB"]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cz<r>"),h:x("eS"),k:x("aX"),I:x("e2"),C:x("Eq<en>"),J:x("Eq<A>"),V:x("ry<eS>"),q:x("ry<ef>"),o:x("ry<l>"),f:x("ry<ek>"),_:x("ry<el>"),n:x("ry<r>"),D:x("Go"),E:x("o<KU>"),M:x("o<aty>"),K:x("o<En>"),u:x("o<O0>"),G:x("o<a4a>"),P:x("o<Eq<en>>"),Q:x("o<Eq<A>>"),Z:x("o<ry<eS>>"),a:x("o<ry<ef>>"),g:x("o<ry<l>>"),Y:x("o<ry<ek>>"),j:x("o<ry<el>>"),cT:x("o<ry<r>>"),F:x("o<D4>"),cl:x("o<So>"),ad:x("o<O6>"),d:x("o<a4f>"),R:x("o<fM>"),c:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dM<m<k>>,jv)>"),L:x("o<+label,run(l,~())>"),ci:x("o<d4<@>>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),cw:x("o<r>"),t:x("o<x>"),r:x("al<fk>"),z:x("al<m<k>>"),c1:x("al<c_t>"),bq:x("al<br5>"),w:x("eT"),W:x("en"),b:x("+(dM<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),c7:x("h_"),cN:x("qG"),v:x("F2"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),be:x("bk<r>"),aF:x("lE<l>"),O:x("aw<l>"),cb:x("aw<l?>"),l:x("b"),cD:x("V"),x:x("aH<f?>"),as:x("aH<E?>"),e:x("aH<aD?>"),bw:x("bjF"),y:x("A"),i:x("r"),bL:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){L.cBz=new D.YG(0,2,null)
L.dCe=new B.c4(Au.k2,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dCm=new B.c4(An.L4,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dCw=new B.c4(P.cW,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dCZ=new B.c4(P.h3,18,null,null,null,null,null,null,null,null,null,null,null,null)
L.dDt=new B.c4(Ai.kC,null,null,null,null,null,null,null,null,null,null,null,null,A5.b43)
L.cC6=new D.atH(null,25,null)
L.ejT=new B.n(I.b3,L.cC6,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pdE","o94",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.npj(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(Q.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["yepl7tplUCzU3R6CxUWtOS/88IE="]=a.current})($__dart_deferred_initializers__);