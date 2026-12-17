((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Aj,A1,Ak,Al,A2,G,P,Am,A3,A4,An,Ao,Ap,Aq,Ar,As,At,Au,Av,Aw,V,A5,Ax,Ay,A={cXs:function cXs(d,e,f,g,h){var _=this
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
_.dx=$},haZ:function haZ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},cXG:function cXG(){},cd2:function cd2(){},cDu:function cDu(d,e,f){this.e=d
this.c=e
this.a=f},
nO1(d){var x,w,v,u,t,s=null,r=T.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).aX(q)
w=new E.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).aX(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=K.dS
break A}t=K.eR
break A}r=A.nb8(u,v?s:new E.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).aX(o)
u=new E.e(d.a.c.b.b).mF(o)
return B.a([r,A.nb8(s,s,new E.e(d.a.c.b.b).pZ(n),w,s,x,u)],y.cl)},
owq(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pg(x.gpz(),t)
x=A.nb8(u,u,new E.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nNH(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=T.wc(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).glb()
s=T.wd(s)
return B.h(B.a([D.b4h(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),D.cJM(new D.bEo(t.c,t.a,t.b,p,0,60,r,s,x),x,I.b3,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nNn(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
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
C.d.D(p,B.a([o,new D.bEJ(n,m,new A.kfq(d),new E.e(x.b.b).glb(),T.wb(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([D.b4h(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),D.cJM(p,w,I.b3,w)],q),C.k,w,C.b,C.j,0,C.c)},
oA_(d){var x=null
return B_.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.llo(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.llp(d),y.H)},
ozp(d){return new A.leG(d)},
nPE(d){var x
d.e.fK(I.ds)
x=d.a.c
new A.lg8().$1(x.c)
x.W()},
ozJ(d){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gjo(),j=J.hg(d.a.c.z.a[3])&&l.gne()
m=d.a.c
x=m.b.b
w=B.d(new E.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=y.p
u=D.b4o(B.a([D.fpo(B7.v7,n,m.gdU(),n,new E.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giC()],v),n,w)
w=d.a.c.b.b
w=B.a([D.nz5(d.e,new E.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.lip(d),new E.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aI(new A.liq(d,l),n)],v)
if(l.gj_()>0){m=B.a([],v)
x=l.a
if(x!==M.fl)m.push(D.nyV(B.d(new E.e(d.a.c.b.b).tk(x),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.lir(d),!0))
for(x=l.d,x=x.gaO(x);x.B();){t=x.gF()
m.push(new D.a48(new B.N(d.a.c.c4(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.lis(d,t),n))}for(x=l.e,x=x.gaO(x);x.B();){t=x.gF()
m.push(new D.a48(new B.N(d.a.c.cW(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.lit(d,t),n))}w.push(Ag.i3(m,I.av,8,8))}if(d.a.c.e)w.push(A.oyh(d))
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
if(j){t=A.ozp(d)
v.push(D.kN(B.d(new E.e(d.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,t))}r=D.atP(v,n,m,N.FM,x)
m=d.a.c
if(m.y!==M.eq){x=B.aL(w,y.l)
x.push(d.jS(new A.liu(r)))
return D.nb6(A.atK(B.h(x,C.k,n,C.b,C.j,12,C.c),n,!1,!0,u),m.gdU())}m=d.c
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
return D.nb6(A.atK(new G.a5(new A.liw(p,d,q,w,k,r,o,new B.aj(m,m)),n),n,!0,!1,u),x.gdU())},
oyh(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nP7(d,V.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.frs(B.d(new E.e(m.b.b).on(V.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,N.KZ),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(I.L,B.a([m,D.Gq(Ak.v6,p,x.gom(),p,new E.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.ax,C.y,I.L,8,8,p)
m=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.E)
for(u=y.aF,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new V.lE(q,u).gaf(0)===0?p:s.d
v.push(new D.KX(s.a,r,s.e,p))}return F.bc(I.fm,B.a([x,D.nb0(!0,v,m)],w),I.ax,C.y,I.L,8,8,p)},
oyw(d,e){var x,w,v,u,t,s,r=null,q=e.a,p=y.N,o=B.cs([q],p),n=d.a.c
if(n.e)x=V.fI(n.d,p).a.k(0,q)
else{p=n.as
x=(p==null?r:p.b.a)===q}p=d.a.c
if(p.e)p=B.b6(x?Ao.tw:Ac.pi,r,r,r,r,r,r,r,r,r,r,r,r,r)
else p=new B.a6(!0,new D.Ep(p.cW(e.e),r,32,r,r),r)
n=d.a.c
w=B.d(E.aW(e.b,n.b.b),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
n=n.c4(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
t=D.zt(!1,p,new A.l93(d,e),x,!1,r,B.d(n+u+new E.e(v).hI(e.f),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),w,r,r)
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
w=B.a([F.R(D.nz8(t,B.a([new D.Oa(n,new A.l94(d,o,e),v,!1),new D.Oa(B.d(new E.e(w.b.b).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),new A.l95(d,o),B.b6(Af.nj,r,r,r,r,r,r,r,r,r,r,r,r,r),!0)],y.ad)),1)],y.p)
if(!d.a.c.e)w.push(new B.n(AW.mh,A.oyF(d,o,q),r))
return F.C(w,C.h,r,C.b,C.j,0,r,r)},
nP7(d,e){var x,w,v,u=null,t=e.gf9(e)&&J.n8(d.a.c.z.a[3],new A.l7U(e)).cK(0,new A.l7W()),s=d.a
if(t){x=s.c
w=new E.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=s.c
w=new E.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=D.cJZ(B.b6(P.cW,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,x,new A.l7X(d,e,t))
s.toString
w=w.b.b
s=B.d(new E.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
s=D.cJZ(B.b6(AV.FW,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,s,new A.l7Y(d,e))
w=B.d(new E.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
return B.a([x,s,D.cJZ(B.b6(Af.nj,u,u,u,u,u,u,u,u,u,u,u,u,u),!0,w,new A.l7Z(d,e))],y.G)},
oyF(d,e,f){var x=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.nz1(!0,new A.l9I(d,f),A.nP7(d,e),x)},
bpP(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpP=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bpP)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpP,w)},
nPs(d,e){return A.bpP(d,e,new A.lfU(d,e))},
ej4(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ej4=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.njW(null,new A.lfj(d),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ej4)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpP(d,e,new A.lfk(d,e,u)),$async$ej4)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ej4,w)},
lae(d){return A.oyS(d)},
oyS(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lae=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.njW(new A.lcK(u,d),new A.lcL(u,d),new E.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new E.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lae)
case 2:return B.ap(null,w)}})
return B.aq($async$lae,w)},
oz8(d){return new A.lel(d)},
oFJ(d){return new G.a5(new A.m3r(d),null)},
njW(d,e,f,g,h,i){var x,w,v=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.d(h,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=d==null?v:new A.mbu(d,i)
return D.ex_(new A.mbw(e),g,w,x,i)}return D.n1g(new A.mbx(d,h,e,f,i),g,i)},
oAX(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=A9.eL[x]
v=new E.e(d.a.c.b.b)
q.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.nba(new A.lxC(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.b4o(B.a([d.giC()],r),t,q)
r=d.c
r.toString
r=B.a2(r,C.aa,y.w).w
return A.atK(A.nhD(d,d.jS(new A.lxl(u,d,s))),t,r.a.a>=1024,!0,q)},
nQ5(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qg(w.Q)
w=d.a.c.b.b
return F.C(B.a([D.Gq(Aq.FZ,x,new A.lra(d),x,new E.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),F.R(B.J(x,x,x,new B.a6(!0,new G.a5(new A.lrb(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.Gq(Ar.TF,x,new A.lrc(d),x,new E.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
oAk(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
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
if(v.length===0)return D.atP(C.aC,Aw.tx,a3,N.FM,B.d(new E.e(a5.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))
x=a5.a.c.pt(w,a6)
t=B.a([],y.u)
for(s=a5.a.c.nj(w),r=s.length,q=y.p,p=y.R,a4=a4.a.dx,o=0;o<s.length;s.length===r||(0,B.H)(s),++o){n=s[o]
m=new E.e(a5.a.c.b.b).ni(n)
if(u)l="\n"
else l=a5.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).aX(k.hq(w)[B.b5(n)-1])
l=B.a([new B.bP(l+k,a3,a3,C.a2,a3,a3,a3,a3,a3,a3,new B.aD(!0,a4,a3,a3,a3,a3,a3,C.aF,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],q)
for(j=C.d.gaO(v),i=new B.mb(j,new A.lqu(n));i.B();){h=j.gF()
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
k.push(new D.D4(new B.N(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.N(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,a3,f,a3,!1,a3,!1,a3,a3))}t.push(new D.O4(new B.N(a3,new B.bP(m,l,a3,C.a2,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.h(k,C.k,a3,C.b,C.j,0,C.c),!1,a3,n,a3))}return D.nyR(t,x,Be.dF,!0,new A.lqv(a5,w),y.k)},
lrL(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lrL=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.njW(new A.ls7(d,u),new A.ls8(d,u),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lrL)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.n1k(t,B.d(new E.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lrL,w)},
nQe(d){return new A.lsI(d)},
oAu(d){return new A.lsS(d)},
lwr(d){var x=0,w=B.ar(y.H),v
var $async$lwr=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(D.n1g(new A.lwY(d),v,y.y),$async$lwr)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fe(H.bj)}return B.ap(null,w)}})
return B.aq($async$lwr,w)},
oAJ(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.lwd(),a7=new E.e(a5.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
a4=a4.cW("maya")
x=B.d(a8.a.c.cW("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.zt(!1,new D.Ep(a4,g,32,g,g),g,!1,g,g,B.d(new E.e(w).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g)
w=B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.Gs(B.a([x,D.zt(!0,B1.G2,A.oAu(a8),!1,!1,g,g,w,g,g)],a4),g,a7,g)
a7=a8.a.c.b.b
w=new E.e(a7).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
a7=new E.e(a7).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.Z)
for(t=y.V,s=0;s<3;++s){r=M.iw[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.ry(r,new B.N([q.j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.b4j(u,a7,new A.lvJ(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.n
x=B.a([new D.ry(0,B.d(new E.e(x).j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.cT)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.dI(C.i.a1(o*100))
l=m+"%"
x.push(new D.ry(o,new B.N(n.j(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.b4j(x,u,new A.lvK(a5),t,y.i))
u=new E.e(a8.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.a)
for(p=y.q,s=0;s<4;++s){k=H.i8[s]
q.push(new D.ry(k,new B.N(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.b4j(q,u,new A.lvL(a5),t,y.aa))
t=a8.a.c.b.b
q=D.atG(new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),!0)
p=a5.c
n=new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.J
j=D.Gs(B.a([a7,x,u,a6.$1(B.h(B.a([q,D.nb7(!0,new A.lvM(a5),B.a([new D.Et(!1,B.d(new E.e(t).j(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.Et(!0,B.d(new E.e(t).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.Q),p,n,y.y)],a4),C.k,g,C.b,C.j,5,C.c))],a4),0,w,g)
w=a8.a.c.b.b
n=new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3)
p=a5.e
i=D.Gs(B.a([a6.$1(D.nz4(new A.lvN(a8),5,60,5,new A.lvO(a5),new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n,g)
n=a8.a.c.b.b
p=new E.e(n).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
h=D.Gs(B.a([D.zt(!1,Ay.x9,g,!1,g,g,g,B.d(new E.e(n).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g)],a4),g,p,g)
p=B.d(new E.e(a8.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.b4o(B.a([a8.giC()],a4),g,p)
a4=a8.c
a4.toString
a4=B.a2(a4,C.aa,y.w).w
return A.atK(A.nhD(a8,new G.a5(new A.lvQ(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
nQN(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
oDz(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.b4o(B.a([D.Gq(B8.C5,x,d.gip(),x,new E.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new G.co(d.giC(),d.z)],y.p),x,v)
w=d.c
w.toString
w=B.a2(w,C.aa,y.w).w
return A.atK(A.nhD(d,d.jS(new A.lNA(d))),x,w.a.a>=1024,!0,v)},
nhD(d,e){var x,w,v,u=null,t=d.c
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
oCg(d,e,f,g){var x,w=null,v=new A.lED(d),u=new A.lEE(),t=e.e
t.toString
t=D.b4h(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
x=f.e
x.toString
return B.h(B.a([u.$2(t,D.b4h(B.d(x,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))),u.$3$level(B.iy(v.$1(e),d.x,w,w),v.$1(f),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oCF(d,e){var x,w,v,u=null,t=d.c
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
return w.dK(O.tV(u,u,x.a.k4,u,u,new A.lFw(x,e),u,u,!0,u,1,!1,new O.cg(t.a,(v==null?$.bF():v).w.gnW().b),u,u,u,1400,y.N))},
oCX(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lGG(j),v),v.l("b7.E"))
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
w=new A.lGa(d,j,s,x,t)
v=d.c
v.toString
v=D.bH(v)
v=D.iU(t,(v==null?$.bF():v).d.a.d)
p=d.a.c.b.b===H.ao?1:2.5
o=C.i.G(q,1,1.35)
p=B.eC(B.b9(new D.kt(l,x?D.xB(t,l):D.iU(t,l),l,l),10*o,AN.ny),new B.p(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.cy:t.dx
m=y.p
n=F.C(B.a([p,new F.au(1,C.R,B.d(o,AO.m7,l,l,l,l,l,l,l,l,s.e.u(n),l,l,l,l,l),l)],m),C.h,l,C.b,C.j,8,l,l)
p=i==null?l:i.a
o=d.c
o.toString
o=O.bS(o)!==K.ab?C.ac:AG.iq
p=B.a([n,O.fn(new A.lGH(x,d,i,s),l,C.dt,o,new G.ax(p,y.cb),l,new B.k1(t.dx,t.db),y.d1)],m)
if(x)p.push(B.d(d.a.c.c4(i.d)+A.nQN(d)+new E.e(d.a.c.b.b).oo(j.a),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))
else{if(r!=null){o=r.a
o=o[1]===H.lc&&o[3]==="maya"}else o=!1
if(o){o=d.a.c
p.push(B.d(new E.e(o.b.b).l5(r,o.cW(r.a[3])),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.f,l,l,l,l,l))}p=B.h(p,C.k,l,C.b,C.j,4,C.c)
o=d.a
if(k)k=w.$1(o.c.a.e.$0())
else{k=o.c.jw(C.eI)
k=Q.lm(new A.lGI(w),d.a.c.a.e.$0(),k,y.k)}return new G.a5(new A.lGJ(q,d,u,new A.lH9(x,d,q,u,t),x,new D.fL(v,new B.n(A1.nh,B.h(B.a([p,k],m),C.k,l,C.cU,C.j,8,C.c),l),AK.lb)),M.iL)},
oDi(d){var x,w=$.dn(),v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0),u=d.a.c.jc(v),t=d.a.c.hq(v)
w=d.c
w.toString
w=D.bH(w)
if(w==null)w=$.bF()
x=d.c
x.toString
x=D.bH(x)
if(x==null)x=$.bF()
return new G.a5(new A.lJt(d,u,t,new A.lJI(w.a,x.b)),null)},
oCp(d,e){var x,w,v,u,t=null,s=d.a.c,r=s.z.a[4]
r=r==null?t:r.b
x=e.a
w=r===x
v=s.c4(e.d)
u=w?v+A.nQN(d)+new E.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
return O.bB(t,!1,new A.lF3(d,e,u,w),e.y,t,!0,t,!0,t,t,!1,new G.ax("plan-"+x,y.O),!0,C.r,!1,t,t,t,new A.lF4(d,e),t,K.em,!1,t,E.aW(e.b,d.a.c.b.b)+", "+u,t,t,t,t)},
mYF(d){var x=0,w=B.ar(y.l),v
var $async$mYF=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(D.o2l(),$async$mYF)
case 3:v=new A.bRa(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYF,w)},
nk9(d){return AB.zF(new A.mce(d),C.ac,null,C.ac,y.H)},
c_h:function c_h(d,e,f){this.c=d
this.d=e
this.a=f},
c_x:function c_x(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEa:function iEa(d){this.a=d},
iEb:function iEb(d){this.a=d},
iEL:function iEL(d){this.a=d},
iEN:function iEN(d){this.a=d},
iJQ:function iJQ(d,e){this.a=d
this.b=e},
iJt:function iJt(d,e,f){this.a=d
this.b=e
this.c=f},
iGc:function iGc(d){this.a=d},
iG1:function iG1(d){this.a=d},
iG2:function iG2(d,e){this.a=d
this.b=e},
iG4:function iG4(d,e){this.a=d
this.b=e},
iGb:function iGb(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iFm:function iFm(d,e){this.a=d
this.b=e},
iFn:function iFn(d,e){this.a=d
this.b=e},
iG5:function iG5(d,e){this.a=d
this.b=e},
iG6:function iG6(d,e){this.a=d
this.b=e},
iG7:function iG7(d,e){this.a=d
this.b=e},
iG8:function iG8(d,e){this.a=d
this.b=e},
iG9:function iG9(d,e){this.a=d
this.b=e},
iGa:function iGa(d){this.a=d},
bXN:function bXN(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ii5:function ii5(d,e){this.a=d
this.b=e},
ihJ:function ihJ(d,e){this.a=d
this.b=e},
ihB:function ihB(d,e){this.a=d
this.b=e},
ihl:function ihl(d,e){this.a=d
this.b=e},
ihk:function ihk(d,e){this.a=d
this.b=e},
ihm:function ihm(d,e){this.a=d
this.b=e},
kfq:function kfq(d){this.a=d},
llp:function llp(d){this.a=d},
llo:function llo(d){this.a=d},
lld:function lld(d){this.a=d},
lkZ:function lkZ(d){this.a=d},
lkK:function lkK(d){this.a=d},
lk0:function lk0(d){this.a=d},
lk_:function lk_(d,e){this.a=d
this.b=e},
ljY:function ljY(){},
ljW:function ljW(d,e){this.a=d
this.b=e},
ljk:function ljk(d,e){this.a=d
this.b=e},
ljZ:function ljZ(d){this.a=d},
leG:function leG(d){this.a=d},
lg8:function lg8(){},
lip:function lip(d){this.a=d},
lgX:function lgX(d){this.a=d},
liq:function liq(d,e){this.a=d
this.b=e},
lgW:function lgW(d){this.a=d},
lir:function lir(d){this.a=d},
lgV:function lgV(){},
lis:function lis(d,e){this.a=d
this.b=e},
lgU:function lgU(d){this.a=d},
lit:function lit(d,e){this.a=d
this.b=e},
lgS:function lgS(d){this.a=d},
liu:function liu(d){this.a=d},
liw:function liw(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
lgR:function lgR(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
l93:function l93(d,e){this.a=d
this.b=e},
l94:function l94(d,e,f){this.a=d
this.b=e
this.c=f},
l8I:function l8I(d,e,f){this.a=d
this.b=e
this.c=f},
l95:function l95(d,e){this.a=d
this.b=e},
l7U:function l7U(d){this.a=d},
l7W:function l7W(){},
l7X:function l7X(d,e,f){this.a=d
this.b=e
this.c=f},
l7E:function l7E(d,e,f){this.a=d
this.b=e
this.c=f},
l7Y:function l7Y(d,e){this.a=d
this.b=e},
l7Z:function l7Z(d,e){this.a=d
this.b=e},
l9I:function l9I(d,e){this.a=d
this.b=e},
lfU:function lfU(d,e){this.a=d
this.b=e},
lfI:function lfI(d,e){this.a=d
this.b=e},
lfj:function lfj(d){this.a=d},
lf9:function lf9(d,e){this.a=d
this.b=e},
lfk:function lfk(d,e,f){this.a=d
this.b=e
this.c=f},
lel:function lel(d){this.a=d},
lcL:function lcL(d,e){this.a=d
this.b=e},
lcl:function lcl(d,e){this.a=d
this.b=e},
lbT:function lbT(d,e,f){this.a=d
this.b=e
this.c=f},
lbd:function lbd(d,e){this.a=d
this.b=e},
lat:function lat(d,e){this.a=d
this.b=e},
lbe:function lbe(d,e){this.a=d
this.b=e},
las:function las(d,e){this.a=d
this.b=e},
lbf:function lbf(d,e){this.a=d
this.b=e},
lar:function lar(d,e){this.a=d
this.b=e},
lbg:function lbg(d,e){this.a=d
this.b=e},
laq:function laq(d,e){this.a=d
this.b=e},
lcK:function lcK(d,e){this.a=d
this.b=e},
lcm:function lcm(d,e){this.a=d
this.b=e},
lcn:function lcn(d,e,f){this.a=d
this.b=e
this.c=f},
lbU:function lbU(d){this.a=d},
m3r:function m3r(d){this.a=d},
clp:function clp(d,e){this.a=d
this.b=e},
br0:function br0(d,e){this.b=d
this.a=e},
mbw:function mbw(d){this.a=d},
mbu:function mbu(d,e){this.a=d
this.b=e},
mb0:function mb0(d,e){this.a=d
this.b=e},
mbx:function mbx(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
maZ:function maZ(d,e){this.a=d
this.b=e},
mb_:function mb_(d){this.a=d},
lxC:function lxC(d){this.a=d},
lxl:function lxl(d,e,f){this.a=d
this.b=e
this.c=f},
lx4:function lx4(d,e,f){this.a=d
this.b=e
this.c=f},
lra:function lra(d){this.a=d},
lrb:function lrb(d,e){this.a=d
this.b=e},
lrc:function lrc(d){this.a=d},
lqv:function lqv(d,e){this.a=d
this.b=e},
lqu:function lqu(d){this.a=d},
lsI:function lsI(d){this.a=d},
ls8:function ls8(d,e){this.a=d
this.b=e},
ls7:function ls7(d,e){this.a=d
this.b=e},
lrX:function lrX(d,e){this.a=d
this.b=e},
lsS:function lsS(d){this.a=d},
lwY:function lwY(d){this.a=d},
lwB:function lwB(d){this.a=d},
lwC:function lwC(d){this.a=d},
lwd:function lwd(){},
lvJ:function lvJ(d){this.a=d},
ltx:function ltx(d,e){this.a=d
this.b=e},
lvK:function lvK(d){this.a=d},
ltv:function ltv(d,e){this.a=d
this.b=e},
lvL:function lvL(d){this.a=d},
ltu:function ltu(d,e){this.a=d
this.b=e},
lvM:function lvM(d){this.a=d},
ltt:function ltt(d,e){this.a=d
this.b=e},
lvN:function lvN(d){this.a=d},
lvO:function lvO(d){this.a=d},
lts:function lts(d,e){this.a=d
this.b=e},
lvQ:function lvQ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aTW:function aTW(d,e){this.c=d
this.a=e},
c02:function c02(){this.d=$
this.c=this.a=null},
iMS:function iMS(d){this.a=d},
iMs:function iMs(d){this.a=d},
iLY:function iLY(d,e){this.a=d
this.b=e},
iMt:function iMt(d){this.a=d},
iLX:function iLX(d,e){this.a=d
this.b=e},
iMu:function iMu(d){this.a=d},
iLW:function iLW(d,e){this.a=d
this.b=e},
lNA:function lNA(d){this.a=d},
lMx:function lMx(d){this.a=d},
lLD:function lLD(){},
lLE:function lLE(d){this.a=d},
lLF:function lLF(d){this.a=d},
lLG:function lLG(d,e){this.a=d
this.b=e},
lLH:function lLH(d,e){this.a=d
this.b=e},
lMZ:function lMZ(){},
lED:function lED(d){this.a=d},
lEE:function lEE(){},
lFw:function lFw(d,e){this.a=d
this.b=e},
lGG:function lGG(d){this.a=d},
lH9:function lH9(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lHL:function lHL(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lHz:function lHz(d){this.a=d},
lHj:function lHj(d){this.a=d},
lHB:function lHB(d){this.a=d},
lHc:function lHc(d){this.a=d},
lHA:function lHA(d){this.a=d},
lHh:function lHh(d,e,f){this.a=d
this.b=e
this.c=f},
lHi:function lHi(d){this.a=d},
lGa:function lGa(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lGH:function lGH(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGI:function lGI(d){this.a=d},
lGJ:function lGJ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lJI:function lJI(d,e){this.a=d
this.b=e},
lJt:function lJt(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lF4:function lF4(d,e){this.a=d
this.b=e},
lF3:function lF3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
dF3:function dF3(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
jeo:function jeo(){},
dAP:function dAP(d,e,f){this.c=d
this.d=e
this.a=f},
j7d:function j7d(d,e){this.a=d
this.b=e},
brj:function brj(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_q:function m_q(){},
m_5:function m_5(d){this.a=d},
lZx:function lZx(d){this.a=d},
lZz:function lZz(d){this.a=d},
lZA:function lZA(d){this.a=d},
m03:function m03(d,e){this.a=d
this.b=e},
lYH:function lYH(d){this.a=d},
lY5:function lY5(d){this.a=d},
lY8:function lY8(d){this.a=d},
lY6:function lY6(d){this.a=d},
lY7:function lY7(d){this.a=d},
lXr:function lXr(d){this.a=d},
m0q:function m0q(d){this.a=d},
bRa:function bRa(d,e){this.c=d
this.a=e},
edx:function edx(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kNR:function kNR(d){this.a=d},
kNS:function kNS(d){this.a=d},
kNT:function kNT(d){this.a=d},
kNP:function kNP(d){this.a=d},
kNQ:function kNQ(d){this.a=d},
kNO:function kNO(d,e){this.a=d
this.b=e},
kNN:function kNN(d){this.a=d},
kNM:function kNM(d){this.a=d},
mce:function mce(d){this.a=d},
clW:function clW(d,e){this.c=d
this.a=e},
atK(d,e,f,g,h){return new D.O9(d,h,e,g,f,null)},
nb8(d,e,f,g,h,i,j){return new D.Sr(g,i,j,d,h,!0,e,null,null,f,null)}},L,D,N,A6,Az,AA,AB,E,Q,AC,M,AD,S,Y,AE,A7,H,AF,AG,A8,AH,AI,T,A9,AJ,Aa,Z,AK,AL,AM,AN,AO,Ab,Ac,Ad,AP,O,U,R,AQ,AR,AS,AT,AU,Ae,AV,Af,AW,Ag,AX,AY,K,F,I,AZ,B_,B0,B1,Ah,B2,B3,B4,B5,B6,Ai,B7,B8,B9,Ba,Bb,Bc,Bd,Be,A_,A0,Bf,Bg,Bh,Bi,Bj,W,X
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
Aa=c[178]
Z=c[210]
AK=c[1021]
AL=c[692]
AM=c[355]
AN=c[1018]
AO=c[1019]
Ab=c[1020]
Ac=c[1003]
Ad=c[1015]
AP=c[749]
O=c[347]
U=c[329]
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
A.cXs.prototype={
seJ(d){var x=this
if(d.i(0,x.bW))return
x.bW=d
x.cJ=new A.br0(d,null)
x.bJ()},
sfj(d){if(d===this.bP)return
this.bP=d
this.bJ()},
sv2(d){if(d.i(0,this.cf))return
this.cf=d
this.bJ()},
aU(d){this.cJ=new A.br0(this.bW,null)
this.bst(d)},
aw(){this.cJ=null
this.bsu()},
m(){this.cJ=null
this.kE()},
J(d,e){var x,w=this,v=w.A$
if(v==null||!v.dy.w)return
x=new A.haZ(w,d,e,w.bm2())
switch(w.bP.a){case 0:x.$0()
v=w.A$
v.toString
d.f_(v,e)
break
case 1:d.f_(v,e)
x.$0()
break}}}
A.cXG.prototype={
gmB(){var x=this.A$
if(x!=null)return x.gmB()
return F.iO.prototype.gmB.call(this)},
eR(d){if(!(d.b instanceof F.F4))d.b=new F.F4(C.J)},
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
A.cd2.prototype={
aU(d){var x
this.dM(d)
x=this.A$
if(x!=null)x.aU(d)},
aw(){this.dN()
var x=this.A$
if(x!=null)x.aw()}}
A.cDu.prototype={
aK(d){var x=new A.cXs(this.e,C.S,B.Qp(d,null),null,B.aT())
x.aI()
x.sbp(null)
return x},
b_(d,e){e.seJ(this.e)
e.sfj(C.S)
e.sv2(B.Qp(d,null))}}
A.c_h.prototype={
p(){return new A.c_x()}}
A.c_x.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
ciG(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return D.atP(C.aC,Ap.xa,v,N.FM,B.d(new E.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=D.bH(u)
if(x==null)x=$.bF()
u=w.a
return new Q.qJ(u.c.a.c,u.d,new A.iEa(x),new A.iEb(w),M.lt,v)},
b63(){return new AY.t7(new A.iEL(this),new A.iEN(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJQ(this,d),null,this.a.c.a.c,null)}}
A.bXN.prototype={
h(d){var x,w=this,v=null,u=B.d(w.d,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),t=B.S(d,C.z)
t=t==null?v:t.gS()
t=(t==null?C.w:t).Z(1)>=1.6?B.d(w.c.fO(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v):v
x=B.S(d,C.z)
x=x==null?v:x.gS()
x=(x==null?C.w:x).Z(1)>=1.6?v:B.d(w.c.fO(w.e),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return D.zt(!1,v,new A.ii5(w,d),!1,v,v,t,u,v,x)}}
A.clp.prototype={
wi(d){return new A.br0(this,null)},
i(d,e){if(e==null)return!1
return e instanceof A.clp&&e.a.i(0,this.a)&&e.b===this.b},
ga7(d){return B.aH(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.br0.prototype={
my(d,e,f){var x=f.e,w=e.a,v=e.b,u=this.b
return D.y8(d,new B.y(w,v,w+x.a,v+x.b),u.a,C.ae,N.kB,u.b,C.U,1)}}
A.aTW.prototype={
p(){return new A.c02()}}
A.c02.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=Q.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bv(new A.iMS(this),null,this.gc_(),null)}}
A.dF3.prototype={
h(a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=D.bH(a4)
if(a3==null)a3=$.bF()
x=a3.a
w=$.dn()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.jeo())
s=t<=0?60:C.i.a1(O.Ts(1,!0,t/60,0,0,2).d*60)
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
h=B.U(B.an(v),B.av(v),B.aF(v)+g,0,0,0,0)
h=q.gcr()[B.b5(h)-1]
e=q.aX(f)
d=""+g
a0=B.U(B.an(v),B.av(v),B.aF(v)+g,0,0,0,0)
a0=a0.a===w.a&&a0.b===w.b&&a0.c===w.c
if(i){a1=B.U(B.an(v),B.av(v),B.aF(v)+g,0,0,0,0)
a1=(q.a===H.ao?H.cd[B.b5(a1)-1]:q.gcr()[B.b5(a1)-1])[0]}else{a1=B.U(B.an(v),B.av(v),B.aF(v)+g,0,0,0,0)
a1=q.a===H.ao?H.cd[B.b5(a1)-1]:q.gcr()[B.b5(a1)-1]}d=B.h(B.a([new F.bn(1,C.a8,new A.dAP(f/s,a0,new G.ax("today-day-slot-"+d,j)),a2),new B.N(a1,a2,p,a2,a2,a2,a2,a2,a2,a2,1,a2,a2,a2,a2,a2,new G.ax("today-day-label-"+d,j))],n),C.h,a2,C.b,C.j,4,C.c)
m.push(new F.bn(1,C.a8,new B.di(new B.fZ(a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,h+", "+e,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2,a2,a2,a2),!1,!1,a2,!0,!1,d,a2),a2))}return new D.fL(r,new B.n(A1.nh,B.h(B.a([o,F.R(new B.ad(new B.ai(a2,a2,new B.c6(new B.at(x.x,1,C.O,-1),C.p,C.p,C.p),a2,a2,a2,a2,C.V),C.S,F.C(m,C.k,a2,C.b,C.j,0,a2,a2),A_.AG),1)],n),C.k,a2,C.b,C.j,3,C.c),a2),M.iM)}}
A.dAP.prototype={
h(d){var x=D.bH(d)
return new G.a5(new A.j7d(this,(x==null?$.bF():x).a),null)}}
A.brj.prototype={
gfi(){var x=this.d
return x===$?this.d=AC.zI(new A.m_q()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.R()},
cG(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cG=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghT())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(D.n1g(new A.m_5(r),p,y.y),$async$cG)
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
u=(u==null?v:u.ghT())===!0&&w.a.c.jz()}else u=!1
if(u){AE.wp()
u=w.gfi()
x=w.c
x.toString
u=$.aE.CW$.x.v(0,u.c)
if(u==null)u=x
D.n1k(u,B.d(new E.e(w.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v,v)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fe(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i5(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new E.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.M)
for(v=0;v<4;++v){u=H.bJ[v]
t=new E.e(q.a.c.b.b)
s=u.a
w.push(new D.atD(new B.N([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new A.m03(q,u),new B.c4(A3.rq[s],p,p,p,p,p,p,p,p,p,p,p,p,p),p))}t=B.d(new E.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cJO(B.b6(P.fH,p,p,p,p,p,p,p,p,p,p,p,p,p),t,A.nQe(q),p))
t=B.d(new E.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
w.push(D.cJO(B.b6(AQ.ow,p,p,p,p,p,p,p,p,p,p,p,p,p),t,q.gip(),p))
t=q.a.c
if(t.as!=null){t=B.d(new E.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=q.c
s.toString
r=S.et()
w.push(D.cJO(p,t,q.gi9(),Y.ie(s,new B.cG(C.cT,!S.et(),!1,!1,r,C.aO),!0)))}D.o4n(x,w,o)},
giC(){var x,w=new E.e(this.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=S.et()
return D.Gq(L.dD6,null,this.gkT(),null,w+"  "+Y.ie(v,new B.cG(C.f8,!S.et(),!1,!1,x,C.aO),!0))},
jS(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new E.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new E.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=D.atP(B.a([D.kN(B.d(O.T(v).ghQ(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,s.gdU())],y.p),t,x,N.a93,w)
s=w
break
case 0:s=new E.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(L.ek7)
s=B.J(t,t,t,D.Gs(x,t,t,t),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bv(new A.lYH(this),null,this.a.c,null)},
aGx(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k="Hours logged",j="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",i="\u8a18\u9332\u3057\u305f\u6642\u9593",h="Erfasste Stunden",g=y.k,f=J.kz(7,g)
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
o=B.a([new D.D5(r,q,(p==null?$.bF():p).a.cy)],y.F)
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
return B.J(l,l,l,new B.a6(!0,D.nyT(155*g,u,new E.e(m.a.c.b.b).j(k,j,i,h),o,new At.r8("","",l,new A.m0q(m))),l),!1,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,q,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,r)}}
A.bRa.prototype={
p(){return new A.edx(new B.al(null,y.bq))}}
A.edx.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=Q.uy(x,v.a.c,$.oa2())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bv(new A.kNR(this),null,this.gfz().b,null)}}
A.clW.prototype={
p(){var x=null,w=y.z
return new A.brj(new F.cC(I.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","A(ha)","YJ(c)","a5()","eH(c,D)","fg(c)","~()","bX<~>()","atO()","ka<l>(c,D)","YM<~>(b(c))","O9(c)","atI(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","LZ(c)","~(en)","yo(c,D)","b8(c,cC,~()?)","a4e(c,~(),A)","Ob(c)","~(el)","~(ek)","hv(c,D)","hv(c)","k9<a8?>(c,b?)","a5(c,b?)","aTW(c)","~(eS)","~(ef)","ho(c,b?)","Ob(c,iF<aX>)","b(Ob)","v_(c,jS)","~(bV)","atT(c,e0)","Er(c,bV,Y<V>)","D4(c,Y<V>,b?)","l(r,ff)","a4i(b)","b(c,dU,hL)","b(c,hH)","l(r,l,ff)","atB(c,b?)","BM(dC)","~(Gr)"])
A.haZ.prototype={
$0(){var x,w,v,u=this,t=u.a,s=t.cJ
s.toString
x=u.d
w=x.a
v=x.b
return s.my(u.b.geg(),u.c.au(0,new B.p(w,v)),t.cf.Mx(new B.E(x.c-w,x.d-v)))},
$S:0}
A.iEa.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.e,C.a1,x,x,x,x)},
$S:59}
A.iEb.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.aW(t[5],u)
x=t[2]
w=x==="maya"?K.cf:K.eZ
x=v.cW(x)
v=t[0]
return D.ok3(null,e.c,x,w,t[3],u,v)},
$S:z+12}
A.iEL.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEN.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(D.bF2(e,!0,x,x,x,x,x,x,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,x,x,x,!1,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x),1),D.Gq(Ax.qb,x,f,x,new E.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+16}
A.iJQ.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iJt(x,v,this.b),null,v,null)},
$S:12}
A.iJt.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2="Erledigt",a3="Reminder",a4="Erinnerung",a5=this.a,a6=this.b,a7=a5.a.c.a.c.jG(a6.b.a),a8=a5.a.c.a.c.x===H.h7,a9=B.a2(this.c,C.aa,y.w).w.a.a>=600,b0=a6.b,b1=a6.c?a6.jl(new E.e(a5.a.c.a.c.b.b)):C.dE,b2=a5.a,b3=b2.c,b4=D.b4o(C.aC,a5.giv(),B.d(new E.e(b3.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h))
if(a8){b3=a9?h:a5.b63()
x=b3
b3=b2
b2=x}else{b2=b3.c
b2.toString
b3=S.et()
b3=Y.ie(b2,new B.cG(C.cT,!S.et(),!1,!1,b3,C.aO),!0)
b2=a6.ghT()?a5.a.c.gi9():h
w=a5.a
b3=D.nbc(D.O3(!1,B.d(new E.e(w.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),L.dCE,h,b2),b3)
b2=b3
b3=w}b3=b3.c.a.c
w=b3.x
b3=b3.b.b
v=y.p
b3=B.a([D.nba(new A.iG1(a5),w.a,B.a([B.d(new E.e(b3).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new E.e(b3).pJ(a7.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a8){a6=B.a([a5.ciG()],v)
if(a9)a6.push(a5.b63())
C.d.D(b3,a6)}else{w=D.frs(B.d(b0.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,N.KZ)
u=new E.e(a5.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=D.bF2(a5.ged(),!0,h,b1.v(0,"title"),h,h,h,h,h,h,h,u,1,h,new A.iG2(a5,a6),h,h,!1,h,h,h)
t=new E.e(a5.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=D.nbb(a5.giQ(),h,h,t,7,3,new A.iG4(a5,a6))
s=new E.e(a5.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=D.nyY($.dn(),b1.v(0,"due"),r,s,q,a6.gqG(),b0.f)
s=D.atG(new E.e(a5.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),!0)
r=C.q.G(b0.r,5,480)
p=a5.a.c.a.c.b.b
r=B.a([s,new B.a7(C.F,h,h,D.nz7(new E.e(p).ga2k(),480,5,new A.iG5(a6,b0),new E.e(p).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),5,r),h)],v)
o=b1.v(0,"estimate")
if(o!=null)r.push(D.bEi(h,o,h,h))
s=B.h(r,C.k,h,C.b,C.j,4,C.c)
r=a5.a.c.a.c.b.b
p=D.atG(new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1),!0)
r=new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.P)
for(m=y.C,l=0;l<3;++l){k=M.j3[l]
j=new E.e(a5.a.c.a.c.b.b)
n.push(new D.Et(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=B.h(B.a([p,D.nb7(!0,new A.iG6(a6,b0),n,b0.w,r,y.W)],v),C.k,h,C.b,C.j,6,C.c)
p=D.atG(new E.e(a5.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),!0)
n=B.a([],v)
for(m=b0.x.a,l=0;l<3;++l){i=H.hQ[l]
j=new E.e(a5.a.c.a.c.b.b)
n.push(new D.a48(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iG7(a6,i),h))}p=B.h(B.a([p,Ag.i3(n,I.av,8,8)],v),C.v,h,C.b,C.j,6,C.c)
n=a5.a.c.a.c.b.b
m=b0.z
n=B.a([D.zt(!1,h,h,!1,h,h,h,B.d(new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),D.nyU(new A.iG8(a6,b0),new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",a2),b0.y),h),D.zt(!1,h,h,!1,h,h,h,B.d(new E.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),D.nz9(new A.iG9(a6,b0),new E.e(n).j(a3,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",a4),m),h)],v)
if(m){m=a5.a.c.a.c.b.b
n.push(new A.bXN(new E.e(m),new E.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b0.Q,new A.iGa(a6),h))}C.d.D(b3,B.a([new B.a7(C.F,h,h,w,h),u,t,new G.a5(new A.iGb(a5,b0,b1,a6),h),q,s,r,p,D.Gs(n,0,h,h)],v))}return F.pL(!1,A.atK(B.h(b3,C.k,h,C.b,C.j,18,C.c),b2,!1,!0,b4),new A.iGc(a5),y.X)},
$S:z+23}
A.iGc.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iG1.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=Bd.ln[d]
x.W()
return null},
$S:2}
A.iG2.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iG4.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGb.prototype={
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
t=D.nb3(l.a.c.a.c.gkX(),r.v(0,"project"),m,x,new A.iFm(q,v),t,!0,v.d,p)
x=l.a.c.a.c.b.b
o=new E.e(x).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
x=new E.e(x).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
u=B.a([],u)
for(s=0;s<5;++s)u.push(H.bS[s].a)
return F.bc(I.L,B.a([new B.u(k,m,t,m),new B.u(k,m,D.nb3(l.a.c.a.c.gkU(),r.v(0,"assignee"),x,o,new A.iFn(q,v),u,!0,v.e,p),m)],y.p),I.av,C.y,I.L,16,16,m)},
$S:z+4}
A.iFm.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFn.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iG5.prototype={
$1(d){var x=this.a
x.b=this.b.oz(d)
x.W()
return null},
$S:2}
A.iG6.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+14}
A.iG7.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iG8.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:23}
A.iG9.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iGa.prototype={
$1(d){var x=this.a
x.b=x.b.oE(d)
x.W()
return null},
$S:2}
A.ii5.prototype={
$0(){return this.blw()},
blw(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t={}
s=v.a
r=s.e
t.a=new D.Gr(C.q.cs(r,60),C.q.a5(r,60))
r=v.b
x=2
return B.ae(D.ex_(new A.ihJ(t,s),r,null,B.d(s.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),y.D),$async$$0)
case 2:u=e
if(u!=null&&r.e!=null)s.f.$1(u.a*60+u.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.ihJ.prototype={
$1(d){return new Ae.fg(new A.ihB(this.a,this.b),null)},
$S:z+5}
A.ihB.prototype={
$2(d,e){var x=null,w=this.a,v=this.b
return B.h(B.a([D.nzd(1,new A.ihl(w,e),v.d,w.a),D.O3(!1,B.d(v.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.ihm(w,d))],y.p),C.h,x,C.b,C.f,16,C.c)},
$S:126}
A.ihl.prototype={
$1(d){return this.b.$1(new A.ihk(this.a,d))},
$S:z+43}
A.ihk.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ihm.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.kfq.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.llp.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iT()},
$S:96}
A.llo.prototype={
$1(d){return A.nk9(new A.lld(this.a))},
$S:106}
A.lld.prototype={
$1(d){var x=this.a
return new B.bv(new A.lkZ(x),null,x.a.c,null)},
$S:137}
A.lkZ.prototype={
$2(d,e){return new G.a5(new A.lkK(this.a),null)},
$S:z+24}
A.lkK.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return T.vX(new A.ljW(w,x),new A.ljY(),new A.ljZ(w),new A.lk_(w,x),462,new A.lk0(w),v,null,y.N)},
$S:z+9}
A.lk0.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.lk_.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.ozJ(x),this.b)},
$S:7}
A.ljY.prototype={
$1(d){return D.nb5(d,null,y.H)},
$S:z+10}
A.ljW.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.ljk(e,x),null),this.b)},
$S:89}
A.ljk.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_h(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.ljZ.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=D.b4o(C.aC,w,B.d(new E.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===M.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new E.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.atK(A.oFJ(AZ.oY(D.atP(C.aC,Aj.Lb,B.d(new E.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),N.FM,x),!1,!1,!1,u)),w,!1,!1,t)},
$S:z+11}
A.leG.prototype={
$0(){return A.nPE(this.a)},
$S:0}
A.lg8.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lip.prototype={
$1(d){var x=this.a.a.c
new A.lgX(d).$1(x.c)
x.W()
return null},
$S:1}
A.lgX.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.liq.prototype={
$1(d){var x,w=null,v=this.a,u=A.oz8(v),t=this.b,s=t.gj_(),r=v.a
if(s===0)t=new E.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new E.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(s).dI(t.gj_())+")"}u=D.kN(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),L.dCu,!1,w,u)
t=v.a.c
s=t.e
t=t.b.b
x=[u,D.kN(B.d(s?new E.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,!1,w,new A.lgW(v))]
return Aa.tq(C.d.gai(x),w,w,6,C.d.gb5(x),8)},
$S:z+13}
A.lgW.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.lir.prototype={
$1(d){var x=this.a.a.c
new A.lgV().$1(x.c)
x.W()
return null},
$S:3}
A.lgV.prototype={
$1(d){return d.a=M.fl},
$S:z+0}
A.lis.prototype={
$1(d){var x=this.a.a.c
new A.lgU(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lgU.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lit.prototype={
$1(d){var x=this.a.a.c
new A.lgS(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lgS.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+0}
A.liu.prototype={
$0(){return this.a},
$S:z+8}
A.liw.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=(e.b-1080)/2,n=q.a
if(o>n)n=o
x=q.b
w=x.c
w.toString
w=Ba.LN(w)
v=B.aL(q.d,y.l)
u=q.e
t=u.length
if(t===0)v.push(q.f)
else v.push(D.b4h(B.d(new E.e(x.a.c.b.b).oj(t),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)))
v=B.h(v,C.k,p,C.b,C.j,12,C.c)
t=q.r
s=x.c
s.toString
s=B.S(s,C.jj)
s=s==null?p:s.as
r=y.p
return B5.t8(0,p,C.m,p,C.u,p,I.h5,p,p,p,!1,p,C.x,!1,B.a([new F.Ci(new B.K(n,24,n,32+w+q.c.r.d),new B6.LY(B.a([new Bg.oc(v,p),new A.cDu(new A.clp(t,s===!0),Bh.Jh(new A.lgR(u,q.w,t,x),u.length,p),p)],r),p),p)],r))},
$S:z+15}
A.lgR.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a,r=s[e],q=e===0?u.b:C.as
q=AD.Bw(e===s.length-1?u.b:C.as,q)
x=u.c.d
w=B.dl(t,t,x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,!0,t,t,t,t,t,t,t,t)
v=B.a([],y.p)
if(e>0)v.push(L.cBH)
v.push(A.oyw(u.d,s[e]))
return new B.fV(q,t,C.au,B.bs(F.bo(B.h(v,C.k,t,C.b,C.f,0,C.c),t,t,t,t,w,t,t,t),new B.bb(t,t,t,t,t,x,t,t,t)),new G.ax("task-well-row-"+r.a,y.O))},
$S:1248}
A.l93.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l94.prototype={
$0(){var x=this.a,w=this.b
return A.bpP(x,w,new A.l8I(x,w,this.c))},
$S:0}
A.l8I.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.l95.prototype={
$0(){return A.nPs(this.a,this.b)},
$S:0}
A.l7U.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.l7W.prototype={
$1(d){return d.y},
$S:z+1}
A.l7X.prototype={
$0(){var x=this.a,w=this.b
return A.bpP(x,w,new A.l7E(x,w,this.c))},
$S:0}
A.l7E.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.l7Y.prototype={
$0(){return A.ej4(this.a,this.b)},
$S:0}
A.l7Z.prototype={
$0(){return A.nPs(this.a,this.b)},
$S:0}
A.l9I.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.Gq(L.dCm,null,e,null,w+(x===H.ao?"\u060c ":" \xb7 ")+this.b)},
$S:z+17}
A.lfU.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oH(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
D.n1k(u,B.d(new E.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new E.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lfI(w,v))},
$S:0}
A.lfI.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.lfj.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bh[w]
t.push(new D.D4(new B.N(E.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,u,u,new A.lf9(d,v),!1,u,!1,u,u))}return D.Gs(t,u,u,u)},
$S:z+18}
A.lf9.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lfk.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.lel.prototype={
$0(){return A.lae(this.a)},
$S:9}
A.lcL.prototype={
$1(d){return new Ae.fg(new A.lcl(this.a,this.b),null)},
$S:z+5}
A.lcl.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lbT(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.j,12,C.c)},
$S:126}
A.lbT.prototype={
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
for(q=y._,p=0;p<3;++p){o=M.iV[p]
n=new E.e(x.a.c.b.b)
r.push(new D.ry(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=D.b4j(r,u,new A.lbd(t,q),s,y.A)
u=new E.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Y)
for(m=y.f,p=0;p<3;++p){o=M.iZ[p]
l=new E.e(x.a.c.b.b)
n.push(new D.ry(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=D.b4j(n,u,new A.lbe(t,q),r,y.B)
r=new E.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=D.nb2(j,j,l.gkX(),r,new A.lbf(t,q),m,j,t.c,k)
l=new E.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bS[p].a)
return F.bc(I.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,D.nb2(j,j,x.a.c.gkU(),l,new A.lbg(t,q),n,j,t.d,k),j)],y.p),I.av,C.y,I.L,16,24,j)},
$S:z+4}
A.lbd.prototype={
$1(d){return this.b.$1(new A.lat(this.a,d))},
$S:z+19}
A.lat.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lbe.prototype={
$1(d){return this.b.$1(new A.las(this.a,d))},
$S:z+20}
A.las.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lbf.prototype={
$1(d){return this.b.$1(new A.lar(this.a,d))},
$S:17}
A.lar.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lbg.prototype={
$1(d){return this.b.$1(new A.laq(this.a,d))},
$S:17}
A.laq.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lcK.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.Mq(new E.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.lcm(x,d)),new B.Mq(new E.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.lcn(this.a,x,d))],y.L)},
$S:495}
A.lcm.prototype={
$0(){A.nPE(this.a)
this.b.$0()},
$S:0}
A.lcn.prototype={
$0(){var x=this.b.a.c
new A.lbU(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbU.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m3r.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+21}
A.mbw.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+22}
A.mbu.prototype={
$1(d){var x,w,v,u=null,t=this.a.$1(new A.mb0(d,this.b)),s=B.a([],y.p),r=J.cv(t)
if(r.gf9(t)){x=r.gb5(t).b
s.push(D.O3(!1,B.d(r.gb5(t).a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,x))}for(r=r.gC5(t),r=B.fm(r,1,u,r.$ti.l("cp.E")),x=r.$ti,r=new B.dg(r,r.gaf(0),x.l("dg<cp.E>")),x=x.l("cp.E");r.B();){w=r.d
if(w==null)w=x.a(w)
v=w.b
s.push(new D.Go(new B.N(w.a,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),v,u,!1,u,!1,N.a91,u))}return B.h(s,C.k,u,C.b,C.f,8,C.c)},
$S:182}
A.mb0.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbx.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.maZ(d,r.e))
if(o==null)o=Am.X7
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=F.a3(r.c.$1(d),C.m,q,C.u,q,q,q,q,q,q,!1,C.x)
w=B.a([],y.K)
for(v=J.iI(o),u=v.gC5(o),u=B.fm(u,1,q,u.$ti.l("cp.E")),t=u.$ti,u=new B.dg(u,u.gaf(0),t.l("dg<cp.E>")),t=t.l("cp.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.Eq(new B.N(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.Eq(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.mb_(d),!1,!1))
if(v.gf9(o))w.push(new D.Eq(B.d(v.gb5(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb5(o).b,!0,!1))
return D.cJS(w,x,p)},
$S:z+2}
A.maZ.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mb_.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lxC.prototype={
$1(d){var x=this.a.a.c
x.w=A9.eL[d]
x.W()
return null},
$S:2}
A.lxl.prototype={
$0(){return new G.a5(new A.lx4(this.a,this.b,this.c),null)},
$S:z+3}
A.lx4.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b,m=n>=760,l=y.p,k=B.a([],l),j=this.a,i=this.b
if(m)k.push(F.C(B.a([F.R(j,1),new B.u(280,o,A.nQ5(i),o)],l),C.h,o,C.b,C.j,32,o,o))
else C.d.D(k,B.a([j,A.nQ5(i)],l))
switch(this.c.a){case 0:n=i.c
n.toString
n=D.bH(n)
x=(n==null?$.bF():n).b
n=i.a.c
w=n.jc(n.Q)
n=i.a.c
v=n.b.e
u=B0.vc(n)
n=i.c
n.toString
n=B.S(n,C.z)
n=n==null?o:n.gS()
t=(n==null?C.w:n).Z(1)
n=i.a.c.b.b
j=new E.e(n).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new E.e(n).gn4()
r=D.nz0(o,j,o,u.b,o,new E.e(n).ps(w,v),160*C.i.G(t,1,1.6),u.a,s)
s=i.a.c.b.b
q=B.h(B.a([B.d(new E.e(s).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),o,o,o,o,o,o,o,o,o,x.e,o,o,o,o,o),B.d(new E.e(s).aX(v),o,o,o,o,o,o,o,o,o,x.c,o,o,o,o,o),B.d(new E.e(i.a.c.b.b).oV(w,v),o,o,o,o,o,o,o,o,o,x.f,o,o,o,o,o)],l),C.v,o,C.b,C.j,4,C.c)
s=B.a([],l)
if(t>1.4)C.d.D(s,B.a([B.Q(r,o,o),q],l))
else s.push(F.C(B.a([r,F.R(q,1)],l),C.h,o,C.b,C.j,24,o,o))
if(w>0)s.push(i.aGx(i.a.c.Q))
n=A.nQe(i)
s.push(D.O3(!1,B.d(new E.e(i.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),Ad.aCq,o,n))
s=D.cJM(B.h(s,C.k,o,C.b,C.j,12,C.c),o,AA.pa,o)
i=A.oAk(i,m)
n=m?F.C(B.a([F.R(s,2),F.R(i,3)],l),C.v,o,C.b,C.j,24,o,o):B.h(B.a([s,i],l),C.k,o,C.b,C.j,24,C.c)
break
case 1:n=m?(n-24)/2:o
p=A.owq(i)
if(n==null){n=B.a([new Z.hI(A.nO1(i),150,8,o),A.nNH(i)],l)
if(p!=null)n.push(p)
n.push(A.nNn(i,220))}else{j=B.aL(A.nO1(i),y.l)
if(p!=null)j.push(p)
n=B.a([new Z.hI(j,150,8,o),new Z.hI(B.a([A.nNH(i),A.nNn(i,Math.max(220,n*7/12-45))],l),300,24,o)],l)}n=B.h(n,C.k,o,C.b,C.j,24,C.c)
break
default:n=o}k.push(n)
return B.h(k,C.k,o,C.b,C.j,24,C.c)},
$S:16}
A.lra.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lrb.prototype={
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
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:98}
A.lrc.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lqv.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lqu.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lsI.prototype={
$0(){return A.lrL(this.a)},
$S:9}
A.ls8.prototype={
$1(d){return new A.aTW(this.a.a.c,this.b)},
$S:z+25}
A.ls7.prototype={
$1(d){return B.a([new B.Mq(new E.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.lrX(this.b,d))],y.L)},
$S:496}
A.lrX.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lsS.prototype={
$0(){return A.lwr(this.a)},
$S:9}
A.lwY.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.cJS(B.a([new D.Eq(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lwB(d),!1,!1),new D.Eq(B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lwC(d),!0,!0)],y.K),x,v)},
$S:z+2}
A.lwB.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lwC.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lwd.prototype={
$1(d){return new B.n(AL.f3,d,null)},
$S:25}
A.lvJ.prototype={
$1(d){var x=this.a
new A.ltx(x,d).$0()
x.W()
return null},
$S:z+26}
A.ltx.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lvK.prototype={
$1(d){var x=this.a
new A.ltv(x,d).$0()
x.W()
return null},
$S:8}
A.ltv.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lvL.prototype={
$1(d){var x=this.a
new A.ltu(x,d).$0()
x.W()
return null},
$S:z+27}
A.ltu.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lvM.prototype={
$1(d){var x=this.a
new A.ltt(x,d).$0()
x.W()
return null},
$S:3}
A.ltt.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lvN.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+36}
A.lvO.prototype={
$1(d){var x=this.a
new A.lts(x,d).$0()
x.W()
return null},
$S:8}
A.lts.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.lvQ.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?F.C(B.a([F.R(B.h(B.a([v,u,t],s),C.k,w,C.b,C.j,18,C.c),2),F.R(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.h(B.a([v,r,u,t],s),C.k,w,C.b,C.j,18,C.c)},
$S:47}
A.iMS.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new E.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:E.qL(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([D.nyZ($.dn(),p.v(0,"start"),m,u,o,l,q.gpC(),n),D.Gs(B.a([new A.bXN(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iMs(t),u)],k),0,u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(D.bEi(u,x,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.g)
for(m=y.o,w=0;w<3;++w){v=H.bh[w]
n.push(new D.ry(v.a,new B.N(E.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(D.b4j(n,o,new A.iMt(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(D.nbb(u,p.v(0,"note"),q,s,5,2,new A.iMu(t)))
return B.h(k,C.k,u,C.b,C.j,12,C.c)},
$S:85}
A.iMs.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLY(x,d).$0()
w.W()
return null},
$S:2}
A.iLY.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iMt.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLX(x,d).$0()
w.W()
return null},
$S:1}
A.iLX.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iMu.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLW(x,d).$0()
w.W()
return null},
$S:1}
A.iLW.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lNA.prototype={
$0(){return new G.a5(new A.lMx(this.a),null)},
$S:z+3}
A.lMx.prototype={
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
if(t.length===0)q.push(D.zt(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.oCp(b7,t[o]))
p=b7.a.c.b.b
m=B.d(new E.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5)
p=n===0?b5:new E.e(p).nY(new B.aV(t,new A.lLD(),B.aM(t).l("aV<1>")).gaf(0),t.length)
p=p==null?b5:B.d(p,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5)
q.push(D.zt(!1,AS.TH,new A.lLE(b7),!1,b5,b5,p,m,b5,b5))
l=D.Gs(q,52,s,AR.ik)
k=b7.a.c.gnZ()
s=new E.e(b7.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(k.length===0)q.push(D.zt(!1,b5,b5,!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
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
q.push(new B.ac(C.N,b5,C.a0,C.m,B.a([new B.dm(27,0,b5,0,2,b5,g,b5),new D.D4(new B.N(a3,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(a1+a4+b7.a.c.c4(a2[4]),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.u(13,13,new D.fL(d,b5,b5),new G.ax("today-blocks-lead-"+f,i)),b5,b5,b5,!1,b5,!1,b5,b5)],r),b5))}q.push(D.zt(!1,L.dDB,new A.lLF(b7),!1,b5,b5,b5,B.d(new E.e(b7.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),b5,b5))
a5=D.Gs(q,52,s,A0.nx)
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
g=g==null?b5:g.gS()
if((g==null?C.w:g).Z(1)>=1.5)g="\n"
else g=b7.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new D.D4(new B.N(m,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(n+g+b7.a.c.c4(a7.d),b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.c4(AU.q9,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,new G.ax("today-later-lead-"+a7.a,i)),b5,b5,new A.lLG(b7,a7),!1,b5,!1,b5,b5))}a8=D.Gs(q,52,s,A0.nz)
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
break A}q.push(new D.D4(new B.N(m,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.N(d,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5,b5),new B.a6(!0,new B.u(24,24,new Bb.GN(C.K,w,w,w,w,Bc.eE,new D.Ep(j,b5,w,g,new G.ax("today-team-lead-"+n,i)),b5),b5),b5),b5,b5,b5,!1,b5,!1,b5,b5))}b1=D.Gs(q,52,s,A0.m8)
s=b7.a.c.jw(H.iQ)
b2=Q.lm(new A.lLH(b7,u),b7.a.c.a.e.$0(),s,y.k)
s=new A.lMZ()
b3=new G.co(A.oCX(b7),b7.w)
b4=new G.co(A.oDi(b7),b7.y)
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
if(x)C.d.D(q,B.a([U.lT(b5,B.a([new U.fu(b5,b5,B.a([b3,C.an,b4],r))],y.S),A_.nX,R.dC,R.fE),A.oCg(b7,l,b1,t.length!==0),F.C(B.a([F.R(s.$1(B.a([a5,a8],r)),1),F.R(b2,1)],r),C.v,b5,C.b,C.j,24,b5,b5)],r))
else C.d.D(q,B.a([b3,b4,B.iy(l,b7.x,b5,b5),a5,b1,b2,a8],r))
return s.$1(q)},
$S:10}
A.lLD.prototype={
$1(d){return d.y},
$S:z+1}
A.lLE.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lLF.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lLG.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLH.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new E.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(D.zt(!1,k,k,!1,k,k,k,B.d(new E.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k))
for(x=G.a_(j.a.c.z.a[0],0,y.b0),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=y.O,t=this.b,s=e.b;v.B();){r=v.c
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
n=new E.e(n.b.b).l5(q,n.cW(p[3]))
m=j.a.c.b.b
l=E.aW(p[4],m)
p=p[0]
s.toString
p=new E.e(m).oS(p,s)
h.push(new D.D4(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(l+t+B.jF(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c4(o,18,k,k,k,k,k,k,k,k,k,k,k,new G.ax("today-feed-lead-"+r.a,u)),k,k,k,!1,k,!1,k,k))}return D.Gs(h,52,i,Bf.pK)},
$S:z+29}
A.lMZ.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lED.prototype={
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
if(r.a>0)q.push(new D.YK(s==null?52:s,2,p))
q.push(r.b)
C.d.D(w,q)}return new D.fL(x,new B.fV(o,p,C.au,B.h(w,C.k,p,C.cU,C.f,0,C.c),p),d.a)},
$S:z+30}
A.lEE.prototype={
$3$level(d,e,f){var x=f?R.fE:R.m5
return U.lT(null,B.a([new U.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A_.nX,R.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lFw.prototype={
$2(d,e){var x=y.be
return new D.v_(this.a,Av.F2(C.K,new B.aI(this.b,null),null,new B.bh(y.m.a(e.a),new B.bk(0.96,1,x),x.l("bh<bK.T>"))),null)},
$S:z+31}
A.lGG.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lH9.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new E.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new E.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=v.c
x=2
return B.ae(A.oCF(t,new A.lHL(r,t,48*C.i.G(s,1,1.6),s,v.d,v.e)),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lHL.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.Eq(B.d(new E.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.lHz(d),!1,!1)],y.K),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.c)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new A7.bV(E.aW(t.b,s.b.b),q,q,q,q,B.a([s.c4(t.d)],v),q,!0,t.a))}x=r.f
return D.cJS(m,A7.qA(!0,j,q,new A.lHA(n),new A.lHB(n),q,q,new A.lHh(n,x,l),new A.lHi(x),l*k,q,new A.lHj(d),q,p),o)},
$S:z+2}
A.lHz.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lHj.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+32}
A.lHB.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bF2(e.a,!0,x,x,e.b,x,x,x,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,1,x,x,new A.lHc(e),B9.k3,!1,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x)},
$S:z+33}
A.lHc.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.lHA.prototype={
$1(d){var x=null
return new B.n(AF.aX,B.d(new E.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:27}
A.lHh.prototype={
$3(d,e,f){var x,w,v=null,u=B.d(e.a,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
if(f.k(0,C.t)){x=this.a.a.c.b.b===H.ao?A4.aBJ:A4.aBn
x=B.b6(x,v,v,this.b.cy,v,v,v,v,v,v,v,16,v,v)}else x=v
w=B.ag(y.cD)
if(f.k(0,C.t))w.E(0,C.T)
if(f.k(0,C.B))w.E(0,C.B)
return D.atH(v,!1,u,w,W.ep(v,v,v,v,v,v,v,v,v,v,v,v,new B.aJ(new B.E(0,this.c),y.as),v,v,v,v,v,v,v,v,X.aS,v,v),x)},
$S:z+34}
A.lHi.prototype={
$3(d,e,f){var x=null
return B.h(B.a([e,new F.au(1,C.R,new D.fL(D.iU(this.a,12),new B.n(AT.b1,f,x),x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:123}
A.lGa.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new E.e(t).ob(s)
u=new E.e(u.a.c.b.b).oK(x)
t=w.e
t=w.d?t.cy:t.dx
return new B.hf(B.J(v,v,v,A8.cJ(C.F,B.d(x,M.jh,v,v,v,v,v,v,v,v,w.c.a.v6(t,A2.a5,43,1.12),v,C.U,v,v,v),A5.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lGH.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.aW(x.c.b,v)}else v=new E.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jg,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:332}
A.lGI.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lGJ.prototype={
$2(d,e){var x,w,v=this,u=null,t=B.b6(Ac.pi,u,u,u,u,u,u,u,u,u,u,14*C.i.G(v.a,1,1.4),u,u),s=v.b.a.c,r=s.b.b,q=D.O3(!1,B.d(new E.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),t,Ab.hH,s.goq())
t=v.c.length===0
s=t?u:v.d
x=D.kN(B.d(new E.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,!1,Ab.i0,s)
if(v.e)w=Aa.tq(q,u,u,u,x,8)
else{t=t?u:v.d
w=D.O3(!1,B.d(new E.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),Ad.aCr,u,t)}t=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,t,v.f,u),w],y.p),C.k,u,C.cU,C.f,12,C.c)},
$S:16}
A.lJI.prototype={
$4(d,e,f,g){var x=null,w=this.b
return new D.fL(D.iU(this.a,10),new B.n(C.dD,B.J(x,x,x,B.h(B.a([B.d(e,x,x,x,x,x,x,x,x,x,w.r,x,x,x,x,x),A8.cJ(C.F,B.d(f,x,x,x,x,x,x,x,x,x,w.c.d5(A2.a5),x,x,x,x,x),A5.aB)],y.p),C.k,x,C.cU,C.j,3,C.c),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e+", "+g,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),x),new G.ax("today-stat-"+d,y.O))},
$S:383}
A.lJt.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.S(d,C.z)
p=p==null?q:p.gS()
p=(p==null?C.w:p).Z(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).dI(w.gj7().length)
u=new E.e(x.a.c.b.b).aX(r.b)
w=x.a.c.b.b
t=new A.dF3(new E.e(w),r.c,e.b/p<230,q)
p=r.d
s=y.p
s=B.a([U.lT(q,B.a([new U.fu(q,q,B.a([p.$4("tasks",new E.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,v),C.an,p.$4("hours",new E.e(x.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,u)],s))],y.S),Az.YM,R.dC,R.fE)],s)
if(e.d<1/0)s.push(F.R(t,1))
else{p=B.S(d,C.z)
p=p==null?q:p.gS()
s.push(new B.u(q,136*C.i.G((p==null?C.w:p).Z(1),1,1.5),t,q))}return B.h(s,C.k,q,C.b,C.j,12,C.c)},
$S:16}
A.lF4.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.lF3.prototype={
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
if(t)w=W.ep(p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,X.aS,p,new B.aJ(B.dl(p,p,w,p,C.ki,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p),y.e))
else w=q.d?W.ep(p,p,p,p,p,p,p,p,new B.aJ(x.cy,y.x),p,p,p,p,p,p,p,p,p,p,p,p,X.aS,p,A6.b4p):p
s=t||e.k(0,C.B)?1:0
r=x.k2
s=u.IF(e.k(0,C.t)?r:r.C(0),s)
return D.zt(!1,new D.kt(p,s,B.b9(t?B.b6(P.cW,p,p,x.cy,p,p,p,p,p,p,p,17,p,p):p,24,p),new G.ax("today-plan-lead-"+v.a,y.O)),p,!1,p,w,n,o,p,p)},
$S:z+35}
A.jeo.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.j7d.prototype={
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
w=new B.ad(new B.ai(u,u,s,q,u,u,u,C.V),C.S,new B.u(t,x,new D.fL(D.xB(r,w).oA(0),u,u),u),u)
s=w}return B.Q(new B.u(t,u,new D.fL(v,new B.a7(As.be,u,u,s,u),u),u),u,u)},
$S:100}
A.m_q.prototype={
$1(d){return new D.a4i(d,null)},
$S:z+37}
A.m_5.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new E.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.cJS(B.a([new D.Eq(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZx(d),!1,!1),new D.Eq(B.d(new E.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZz(d),!1,!0),new D.Eq(B.d(new E.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZA(d),!0,!1)],y.K),u,v)},
$S:z+2}
A.lZx.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZz.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZA.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m03.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lYH.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=this.a,j=k.a.c
if(!j.f){j=j.b.b
x=B.d(new E.e(j).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
return A.atK(D.atP(B.a([D.O3(!1,B.d(new E.e(j).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),l,l,l,l,l,l,l,l,l,l,l,l,l,l,l),l,l,new A.lY5(k))],y.p),l,l,N.FM,x),l,!1,!0,l)}w=B.a2(d,C.aa,y.w).w.a.a
j=B.a([],y.d)
for(x=G.a_(B.a([new B.v(k.w,K.aG),new B.v(k.x,K.bp),new B.v(k.y,K.bp),new B.v(k.z,K.aG)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new G.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=k.a.c.b.b
j.push(new D.a4k(r.a,new E.e(t).gkh()[s].a,new E.e(t).gkh()[s].b,r.b))}x=k.a.c
v=x.CW
if(w<600)u=K.bl
else u=w<1024?K.cx:K.bM
t=x.as
q=B.a([],y.T)
for(p=0;p<4;++p){o=H.bJ[p]
n=new E.e(k.a.c.b.b)
m=o.a
q.push(new O.dU([n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][m],new B.c4(A3.rq[m],l,l,l,l,l,l,l,l,l,l,l,l,l),l,!0,l))}n=k.a.c.r.a
switch(n){case 0:m=A.oDz(k)
break
case 1:m=A.oA_(k)
break
case 2:m=A.oAX(k)
break
case 3:m=A.oAJ(k)
break
default:m=l}return D.nze(B2.ur(B.J(l,l,l,m,!0,l,l,l,l,l,!1,l,!1,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l,C.o,l),new A.lY6(k),q,!1,u,l,l,new A.lY7(k),l,new A.lY8(k),n,t==null),x.gpF(),v,j)},
$S:135}
A.lY5.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(H.bj)
return null},
$S:0}
A.lY8.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lY6.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=f.b,k=l===K.bM,j=l===K.cx,i=f.a,h=i.k(0,C.Y)
l=this.a
x=l.c
x.toString
x=D.bH(x)
w=(x==null?$.bF():x).a
if(h)v=k&&w.a===C.I?w.db:w.cy
else v=w.dx
u=B.mY(e.b,new B.bb(20,m,m,m,m,v,m,m,m),m)
x=e.a
l=l.c
if(k){l.toString
l=D.bH(l)
l=(l==null?$.bF():l).b.e}else{l.toString
l=D.bH(l)
l=(l==null?$.bF():l).b.r}l=D.ML(l.u(v),w)
t=B.d(x,m,m,m,m,m,m,m,m,m,l,k?C.W:C.a1,m,m,m,m)
if(!k)s=D.iU(w,14)
else s=h?D.ewz(w,m,12):D.bsp(w,m,1,0,12)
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
return j?D.nbc(n,x):n},
$S:z+38}
A.lY7.prototype={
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
x.push(C.i.cc(Ah.ks(m,new B.bP(r,m,m,C.a2,m,m,m,m,m,m,w),q,p)+18))}o=C.d.cK(x,new A.lXr((B.a2(d,C.aa,u).w.a.a-8)/4))
l=B.a([],y.p)
for(v=e.b,t=0;t<4;++t){s=H.bJ[t]
u=o?1:x[s.a]
l.push(new F.bn(u,C.a8,v[s.a],m))}return D.bDZ(G.eq(!0,new B.n(AH.pb,F.C(l,C.h,m,C.b,C.j,0,m,m),m),!0,!1,C.H,!0,!1),C.fp)}n=l===K.bM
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
u=B.d("Stint",m,m,m,m,m,m,m,m,m,D.ML(r.b.c,u.a),m,m,m,m,m)}else{r.toString
u=D.bH(r)
u=B.b6(B3.r7,m,m,(u==null?$.bF():u).a.cy,m,m,m,m,m,m,m,m,m,m)}u=B.a([new B.u(m,56,new B.n(new B.af(x,0,8,0),new B.a7(v,m,m,u,m),m),m),AI.bq],y.p)
C.d.D(u,e.b)
return new B.u(l,m,D.bDZ(G.eq(!0,new B.n(B4.jo,B.h(u,C.k,m,C.b,C.j,0,C.c),m),!0,!1,C.H,!0,!0),C.fq),m)},
$S:z+39}
A.lXr.prototype={
$1(d){return d<=this.a},
$S:41}
A.m0q.prototype={
$3(d,e,f){return new E.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+40}
A.kNR.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz().b,u=new A.kNS(w),t=new A.kNT(v),s=t.$1(C.ae),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.I
break}return D.nyS(q,new A.kNO(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kNP(u),new A.kNQ(u),M.i9,s,"Stint")},
$S:z+41}
A.kNS.prototype={
$1(d){var x=this.a
return new A.clW(x.gfz(),x.e)},
$S:7}
A.kNT.prototype={
$1(d){var x=this.a,w=D.o4D(x.r,x.f,d)
if(x.c)return w.lD(Bj.hZ)
return w},
$S:z+42}
A.kNP.prototype={
$1(d){return B.a([A.nk9(this.a)],y.ci)},
$S:152}
A.kNQ.prototype={
$1(d){return A.nk9(this.a)},
$S:106}
A.kNO.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oF(!0,q)
r=this.a
x=B.az(y.c7,y.aI)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kNM(r))}e.toString
return new Q.ho(s,B.hy(Bi.Do(new AM.hx(x,e,t),new A.kNN(r)),q),t)},
$S:z+28}
A.kNN.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kNM.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mce.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function aliases(){var x=A.cd2.prototype
x.bst=x.aU
x.bsu=x.aw})();(function installTearOffs(){var x=a._instance_0u
x(A.c_x.prototype,"giv","cd",7)
var w
x(w=A.brj.prototype,"gi9","hl",6)
x(w,"gip","ec",7)
x(w,"gkT","i5",6)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.cd2,F.iO)
w(A.cXG,A.cd2)
w(A.cXs,A.cXG)
v(B.dR,[A.haZ,A.ii5,A.ihk,A.ihm,A.leG,A.lgW,A.liu,A.l93,A.l94,A.l8I,A.l95,A.l7X,A.l7E,A.l7Y,A.l7Z,A.lfU,A.lfI,A.lf9,A.lfk,A.lel,A.lat,A.las,A.lar,A.laq,A.lcm,A.lcn,A.mb_,A.lxl,A.lra,A.lrc,A.lsI,A.lrX,A.lsS,A.lwB,A.lwC,A.ltx,A.ltv,A.ltu,A.ltt,A.lts,A.iLY,A.iLX,A.iLW,A.lNA,A.lLE,A.lLF,A.lLG,A.lH9,A.lHz,A.lF4,A.lZx,A.lZz,A.lZA,A.m03,A.lY5,A.kNN,A.kNM])
w(A.cDu,B.ba)
v(B.k,[A.c_h,A.aTW,A.bRa,A.clW])
v(B.m,[A.c_x,A.c02,A.brj,A.edx])
v(B.dV,[A.iEa,A.iEb,A.iJQ,A.iJt,A.iGc,A.iGb,A.ihB,A.lkZ,A.lkK,A.ljW,A.ljk,A.liw,A.lgR,A.lcl,A.lbT,A.m3r,A.lx4,A.lrb,A.lvN,A.lvQ,A.iMS,A.lMx,A.lLH,A.lFw,A.lHB,A.lGI,A.lGJ,A.lJt,A.jeo,A.j7d,A.lYH,A.lY7,A.kNR,A.kNO])
v(B.d7,[A.iEL,A.iEN,A.iG1,A.iG2,A.iG4,A.iFm,A.iFn,A.iG5,A.iG6,A.iG7,A.iG8,A.iG9,A.iGa,A.ihJ,A.ihl,A.kfq,A.llp,A.llo,A.lld,A.lk0,A.lk_,A.ljY,A.ljZ,A.lg8,A.lip,A.lgX,A.liq,A.lir,A.lgV,A.lis,A.lgU,A.lit,A.lgS,A.l7U,A.l7W,A.l9I,A.lfj,A.lcL,A.lbd,A.lbe,A.lbf,A.lbg,A.lcK,A.lbU,A.mbw,A.mbu,A.mb0,A.mbx,A.maZ,A.lxC,A.lqv,A.lqu,A.ls8,A.ls7,A.lwY,A.lwd,A.lvJ,A.lvK,A.lvL,A.lvM,A.lvO,A.iMs,A.iMt,A.iMu,A.lLD,A.lMZ,A.lED,A.lEE,A.lGG,A.lHL,A.lHj,A.lHc,A.lHA,A.lHh,A.lHi,A.lGa,A.lGH,A.lJI,A.lF3,A.m_q,A.m_5,A.lY8,A.lY6,A.lXr,A.m0q,A.kNS,A.kNT,A.kNP,A.kNQ,A.mce])
v(B.i,[A.bXN,A.dF3,A.dAP])
w(A.clp,B.jI)
w(A.br0,B.t6)
x(A.cd2,B.bI)})()
B.cy(b.typeUniverse,JSON.parse('{"cXs":{"iO":[],"bI":["iO"],"O":[],"aY":[]},"cXG":{"iO":[],"bI":["iO"],"O":[],"aY":[]},"cDu":{"ba":[],"aU":[],"b":[]},"c_h":{"k":[],"b":[]},"aTW":{"k":[],"b":[]},"c02":{"m":["aTW"]},"brj":{"m":["clW"]},"bRa":{"k":[],"b":[]},"clW":{"k":[],"b":[]},"c_x":{"m":["c_h"]},"bXN":{"i":[],"b":[]},"clp":{"jI":[]},"br0":{"t6":[]},"dF3":{"i":[],"b":[]},"dAP":{"i":[],"b":[]},"edx":{"m":["bRa"]}}'))
var y=(function rtii(){var x=B.L
return{m:x("cz<r>"),h:x("eS"),k:x("aX"),I:x("e2"),C:x("Et<en>"),J:x("Et<A>"),V:x("ry<eS>"),q:x("ry<ef>"),o:x("ry<l>"),f:x("ry<ek>"),_:x("ry<el>"),n:x("ry<r>"),D:x("Gr"),E:x("o<KX>"),M:x("o<atD>"),K:x("o<Eq>"),u:x("o<O4>"),G:x("o<a4f>"),P:x("o<Et<en>>"),Q:x("o<Et<A>>"),Z:x("o<ry<eS>>"),a:x("o<ry<ef>>"),g:x("o<ry<l>>"),Y:x("o<ry<ek>>"),j:x("o<ry<el>>"),cT:x("o<ry<r>>"),F:x("o<D5>"),cl:x("o<Sr>"),ad:x("o<Oa>"),d:x("o<a4k>"),R:x("o<fM>"),c:x("o<bV>"),T:x("o<dU>"),U:x("o<+(dN<m<k>>,jv)>"),L:x("o<+label,run(l,~())>"),ci:x("o<d5<@>>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),cw:x("o<r>"),t:x("o<x>"),r:x("al<fk>"),z:x("al<m<k>>"),c1:x("al<c02>"),bq:x("al<brj>"),w:x("eT"),W:x("en"),b:x("+(dN<m<k>>,jv)"),b0:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),a5:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),c7:x("h_"),cN:x("qH"),v:x("F4"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),be:x("bk<r>"),aF:x("lE<l>"),O:x("ax<l>"),cb:x("ax<l?>"),l:x("b"),cD:x("V"),x:x("aJ<f?>"),as:x("aJ<E?>"),e:x("aJ<aD?>"),bw:x("bjT"),y:x("A"),i:x("r"),bL:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){L.cBH=new D.YK(0,2,null)
L.dCm=new B.c4(Au.k2,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dCu=new B.c4(An.L4,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dCE=new B.c4(P.cW,16,null,null,null,null,null,null,null,null,null,null,null,null)
L.dD6=new B.c4(P.h3,18,null,null,null,null,null,null,null,null,null,null,null,null)
L.dDB=new B.c4(Ai.kC,null,null,null,null,null,null,null,null,null,null,null,null,A6.b47)
L.cCe=new D.atM(null,25,null)
L.ek7=new B.n(I.b3,L.cCe,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"peE","oa2",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nqf(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(Q.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["750OoU1cFe9uinErG3zhQLKLXuw="]=a.current})($__dart_deferred_initializers__);