((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,Aq,Ar,As,At,A={cr5:function cr5(d,e,f){this.c=d
this.d=e
this.a=f},crA:function crA(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.x=g
_.a=h},eHX:function eHX(d){this.a=d},eHU:function eHU(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},eHV:function eHV(d,e,f){this.a=d
this.b=e
this.c=f},eHW:function eHW(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},cqZ:function cqZ(d,e){this.f=d
this.a=e},eFm:function eFm(){},
nld(d){var x,w,v,u,t,s=null,r=S.wD(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).aZ(q)
w=new E.e(d.a.c.b.b).mz(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).aZ(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=O.e4
break A}t=O.eY
break A}r=A.mHm(u,v?s:new E.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).aZ(o)
u=new E.e(d.a.c.b.b).mz(o)
return B.a([r,A.mHm(s,s,new E.e(d.a.c.b.b).q4(n),w,s,x,u)],y.g)},
o2E(d){var x,w,v,u=null,t=d.a.c.glu().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pz(x.gpN(),t)
x=A.mHm(u,u,new E.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nkT(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=S.wB(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).gkY()
s=S.wC(s)
return B.h(B.a([D.aWo(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),D.Wp(new D.bsy(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nkA(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glu().length,n=d.a,m=d.c
if(o===0){o=new E.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=D.c7(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c6():m).b.f,w,w,w,w,w))}else{o=new E.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=D.c7(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c6():m).b.f,w,w,w,w,w)
n=d.a.c
m=new E.e(n.b.b).j(v,u,t,s)
n=S.wz(n)
x=d.a.c
C.d.D(p,B.a([o,new D.bsN(n,m,new A.jWa(d),new E.e(x.b.b).gkY(),S.wA(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([D.aWo(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),D.Wp(p,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
o5Q(d){var x=null
return B3.w3(B.J(x,x,x,B.u0(C.n,x,d.f,C.e0,B.uY(),new A.kYY(d),x,x,C.jb,!1,x,C.jr),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kYZ(d),y.H)},
o5s(d){return new A.kSD(d)},
nmJ(d){var x
d.e.fN(I.dt)
x=d.a.c
new A.kU_().$1(x.c)
x.W()},
o5D(d){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gjx(),j=J.hf(d.a.c.z.a[3])&&l.gno()
m=d.a.c
x=m.b.b
w=B.d(new E.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=y.p
u=D.aWv(B.a([D.Fh(Al.uU,n,m.ge_(),n,new E.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giM()],v),n,w)
w=d.a.c.b.b
w=B.a([D.n0X(d.e,new E.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.kWn(d),new E.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aJ(new A.kWo(d,l),n)],v)
if(l.gj6()>0){m=B.a([],v)
x=l.a
if(x!==M.fo)m.push(D.n0H(B.d(new E.e(d.a.c.b.b).tU(x),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.kWq(d),!0))
for(x=l.d,x=x.gaO(x);x.B();){t=x.gF()
m.push(new D.aiW(new B.N(d.a.c.ca(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.kWr(d,t),n))}for(x=l.e,x=x.gaO(x);x.B();){t=x.gF()
m.push(new D.aiW(new B.N(d.a.c.d0(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.kWs(d,t),n))}w.push(Ak.i4(m,I.au,8,8))}if(d.a.c.e)w.push(A.o4r(d))
m=B.b2(j?Az.yY:V.Fr,n,n,n,n,n,n,n,n,n,n,n,n,n)
x=d.a
if(j){t=x.c
s=new E.e(t.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
r=s
s=t
t=r}else{t=x.c
s=new E.e(t.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
r=s
s=t
t=r}t=B.d(t,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
s=s.b
if(j){x.toString
x=new E.e(s.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck.")}else{x.toString
x=new E.e(s.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an.")}x=B.d(x,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=B.a([],v)
if(j){s=A.o5s(d)
v.push(D.kG(B.d(new E.e(d.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,s))}q=D.Wp(D.aj5(v,m,x,K.E4,t),n,n,n)
m=d.a.c
if(m.y!==M.es){x=B.aL(w,y.l)
x.push(d.kc(new A.kWt(q)))
return D.mHk(A.aj0(B.h(x,C.k,n,C.b,C.j,16,C.c),n,!1,!0,u),m.ge_())}m=d.c
m.toString
p=B.a2(m,n,y.w).w
m=p.a.a
if(m>=1024)o=32
else o=m>=600?24:16
m=d.a.c
return D.mHk(A.aj0(new F.a6(new A.kWu(o,p,w,k,q,d),n),n,!0,!1,u),m.ge_())},
o4r(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nmi(d,W.fJ(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.eHB(B.d(new E.e(m.b.b).oC(W.fJ(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.E5),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=G.bf(I.K,B.a([m,D.Fh(Ap.uT,p,x.goB(),p,new E.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.az,C.y,I.K,8,8,p)
m=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.U)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.ml(o)
q.D(0,r.d)
r=new W.lO(q,u).gag(0)===0?p:s.b
v.push(new D.JA(s.a,r,s.c,p))}return G.bf(I.fh,B.a([x,D.mHd(!0,v,m)],w),I.az,C.y,I.K,8,8,p)},
o4D(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.cs([r],q),o=d.a.c
if(o.e)x=W.fJ(o.d,q).a.k(0,r)
else{q=o.as
x=(q==null?s:q.b.a)===r}q=d.a.c
q=q.e?new B.a4(!0,new D.Wq(x,C.m,!1,s,s),s):new B.a4(!0,new D.Jy(q.d0(e.e),s,36,L.TL[C.q.a6(C.d.ey(H.bT,new A.kNx(e)),5)],s,s),s)
o=d.a.c
w=B.d(E.aX(e.b,o.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=o.ca(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(o+u+new E.e(v).hK(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=d.a.c
u=o.e?x:s
t=D.xY(u,!1,s,q,new A.kNy(d,e),x,s,!1,s,v,w,s,s,s)
q=o.b.b
q=B.a([new D.Mm(B.d(e.y?new E.e(q).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new E.e(q).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),new A.kNz(d,p,e),B.b2(U.cU,s,s,s,s,s,s,s,s,s,s,s,s,s),!1),new D.Mm(B.d(new E.e(q).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),new A.kNA(d,p),B.b2(Aj.nh,s,s,s,s,s,s,s,s,s,s,s,s,s),!0)],y.o)
q=B.a([G.R(D.n10(B.J(s,s,s,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,x,s,s,s,s,s,s,s,s,C.o,s),q),1)],y.p)
if(!d.a.c.e)q.push(new B.n(As.oh,A.o4O(d,p,r),s))
return G.B(q,C.h,s,C.b,C.j,0,s,s)},
nmi(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.nl(d.a.c.z.a[3],new A.kMx(e)).cJ(0,new A.kMz()),r=d.a
if(s){x=r.c
w=new E.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new E.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b2(s?Ax.Kv:U.cU,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new D.zS(x,new A.kMA(d,e,s),u,!1),new D.zS(B.d(new E.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.kMB(d,e),B.b2(Bd.uQ,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new D.zS(B.d(new E.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.kMC(d,e),B.b2(Aj.nh,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.V)},
o4O(d,e,f){var x=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.n0R(!0,new A.kNX(d,f),A.nmi(d,e),x)},
bls(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$bls=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cK(),$async$bls)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$bls,w)},
nmy(d,e){return A.bls(d,e,new A.kTM(d,e))},
e8p(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e8p=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mSI(null,new A.kTg(d),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e8p)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bls(d,e,new A.kTh(d,e,u)),$async$e8p)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e8p,w)},
kOx(d){return A.o4Y(d)},
o4Y(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kOx=B.ar(function(e,f){if(e===1)return B.an(f,w)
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
return B.ae(A.mSI(new A.kQN(u,d),new A.kQO(u,d),new E.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new E.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kOx)
case 2:return B.ao(null,w)}})
return B.ap($async$kOx,w)},
o5d(d){return new A.kSl(d)},
obA(d){return new F.a6(new A.lFk(d),null)},
mSI(d,e,f,g,h,i){if(B.a2(g,C.ab,y.w).w.a.a<600)return D.mVS(new A.lN6(d,e,i),g,null,h,i)
return D.cl5(new A.lN7(d,h,e,f,i),g,i)},
o6M(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=Ae.eJ[x]
v=new E.e(d.a.c.b.b)
q.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.mHo(new A.l9h(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.aWv(B.a([d.giM()],r),t,q)
r=d.c
r.toString
r=B.a2(r,C.ab,y.w).w
return A.aj0(A.mQw(d,d.kc(new A.l9i(u,d,s))),t,r.a.a>=1024,!0,q)},
nna(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qv(w.Q)
w=d.a.c.b.b
return G.B(B.a([D.Fh(AB.Fw,x,new A.l3D(d),x,new E.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),G.R(B.J(x,x,x,new B.a4(!0,new F.a6(new A.l3E(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.Fh(AC.ST,x,new A.l3F(d),x,new E.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
o6c(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
a4.toString
a4=D.c7(a4)
if(a4==null)a4=$.c6()
x=a5.a.c
w=x.Q
v=x.mA(w)
x=a5.c
x.toString
x=B.S(x,C.z)
x=x==null?a3:x.gT()
u=(x==null?C.w:x).a1(1)>=1.6
if(v.length===0)return D.Wp(D.aj5(C.aE,AH.tg,a3,K.E4,B.d(new E.e(a5.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)),a3,a3,a3)
x=a5.a.c.pJ(w,a6)
t=y.p
s=B.a([],t)
for(r=a5.a.c.nt(w),q=r.length,p=y.am,a4=a4.a.w,o=0;o<r.length;r.length===q||(0,B.H)(r),++o){n=r[o]
m=new E.e(a5.a.c.b.b).nK(n)
if(u)l="\n"
else l=a5.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).aZ(k.hC(w)[B.b7(n)-1])
l=B.a([new B.bQ(l+k,a3,a3,C.a2,a3,a3,a3,a3,a3,a3,new B.aD(!0,a4,a3,a3,a3,a3,a3,C.aH,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],t)
for(j=C.d.gaO(v),i=new B.m3(j,new A.l2X(n));i.B();){h=j.gF()
g=a5.a.c.b.b
f=h.a
e=E.aX(f[3],g)
g=new E.e(g).fV(f[5])
d=new E.e(a5.a.c.b.b).fV(f[1])
a0=a5.a.c
a1=a0.b.b===H.ao?"\u060c ":" \xb7 "
a0=a0.ca(f[4])
a2=u?"\n"+new E.e(a5.a.c.b.b).aZ(f[1]-f[5]):""
f=u?a3:new B.N(new E.e(a5.a.c.b.b).aZ(f[1]-f[5]),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
k.push(new D.Fi(new B.N(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.N(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,f,a3,a3,!1,a3,a3,a3,!1,a3,a3,a3))}s.push(new D.a1q(new B.N(a3,new B.bQ(m,l,a3,C.a2,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.h(k,C.k,a3,C.b,C.j,0,C.c),a3,a3,n,a3))}return D.n0C(s,x,Bg.dK,!0,new A.l2Y(a5,w),y.k)},
o72(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kt(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.am(a0),B.au(a0),B.aF(a0)+x,0,0,0,0)
w=d.a.c.hC(a0)
v=y.s
u=B.a([],v)
for(f=F.a_(e,0,f),t=J.P(f.a),f=f.b,s=new F.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.X())
q=d.a.c.b.b
u.push(new E.e(q).gct()[B.b7(r.b)-1]+" "+new E.e(q).aZ(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gT()
f=(f==null?C.w:f).a1(12)
t=d.a.c.b.b
s=new E.e(t).j(j,i,h,g)
t=C.d.aE(u,new E.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.ci[B.b7(o)-1]:new E.e(u).gct()[B.b7(o)-1])}u=new E.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=F.a_(w,0,y.q),n=J.P(q.a),q=q.b,m=new F.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.X())
r.push(new N.cO(l.a,l.b/60))}u=B.a([new N.di(u,r)],y.c)
r=new E.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a4(!0,D.n0E(v,new A.l9v(d),180*C.i.H(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
l3T(d){var x=0,w=B.aq(y.H),v,u,t
var $async$l3T=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mSI(new A.l4p(d,u),new A.l4r(d,u),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$l3T)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.mzE(t,new E.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ao(null,w)}})
return B.ap($async$l3T,w)},
l4E(d){return new A.l4L(d)},
o6u(d){return new A.l52(d)},
l8o(d){var x=0,w=B.aq(y.H),v
var $async$l8o=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(D.cl5(new A.l8S(d),v,y.y),$async$l8o)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fg(H.bk)}return B.ao(null,w)}})
return B.ap($async$l8o,w)},
o6z(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.l8a(),a7=B.d(new E.e(a5.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=a4.d0("maya")
x=B.d(a8.a.c.d0("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.xY(g,!1,g,new D.Jy(a4,g,36,g,g,g),g,!1,g,g,g,B.d(new E.e(w).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g,g)
w=B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.Wu(B.a([x,D.xY(g,!0,g,B5.FA,A.o6u(a8),!1,g,!1,g,g,w,g,g,g)],a4),g,a7)
a7=a8.a.c.b.b
w=B.d(new E.e(a7).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a7=new E.e(a7).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.G)
for(t=y.j,s=0;s<3;++s){r=M.iB[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.rd(r,new B.N([q.j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.aWp(u,a7,new A.l6e(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.A
x=B.a([new D.rd(0,B.d(new E.e(x).j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.K)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.dI(C.i.a3(o*100))
l=m+"%"
x.push(new D.rd(o,new B.N(n.j(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.aWp(x,u,new A.l6f(a5),t,y.bk))
u=new E.e(a8.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.Q)
for(p=y.E,s=0;s<4;++s){k=H.i9[s]
q.push(new D.rd(k,new B.N(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.aWp(q,u,new A.l6g(a5),t,y.aa))
t=a8.a.c.b.b
q=D.cqY(B.d(new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),!0)
p=a5.c
n=new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.x
j=D.Wu(B.a([a7,x,u,a6.$1(B.h(B.a([q,D.mHl(!0,new A.l6h(a5),B.a([new D.Dz(!1,B.d(new E.e(t).j(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.Dz(!0,B.d(new E.e(t).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.f),p,n,y.y)],a4),C.k,g,C.b,C.j,8,C.c))],a4),20,w)
w=a8.a.c.b.b
n=B.d(new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=a5.e
i=D.Wu(B.a([a6.$1(D.n0W(new A.l6i(a8),5,60,5,new A.l6j(a5),new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n)
n=a8.a.c.b.b
p=B.d(new E.e(n).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=D.Wu(B.a([D.xY(g,!1,g,AJ.wN,g,!1,g,g,g,g,B.d(new E.e(n).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g,g)],a4),g,p)
p=B.d(new E.e(a8.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.aWv(B.a([a8.giM()],a4),g,p)
a4=a8.c
a4.toString
a4=B.a2(a4,C.ab,y.w).w
return A.aj0(A.mQw(a8,new F.a6(new A.l6k(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
nnP(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gT()
if((x==null?C.w:x).a1(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
o9u(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.aWv(B.a([D.Fh(Bc.BN,x,d.gis(),x,new E.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new F.co(d.giM(),d.z)],y.p),x,v)
w=d.c
w.toString
w=B.a2(w,C.ab,y.w).w
return A.aj0(A.mQw(d,d.kc(new A.lp4(d))),x,w.a.a>=1024,!0,v)},
mQw(d,e){var x,w,v,u=null,t=d.c
t.toString
x=y.w
if(!(B.a2(t,C.ab,x).w.a.a>=1024))return e
t=d.c
t.toString
w=B.a2(t,u,x).w
x=w.a.a
if(x>=1024)v=32
else v=x>=600?24:16
return new B.a7(C.N,u,1,new B.t(new B.E(0,1136+2*v,0,1/0),new B.n(new B.K(v,24,v,32+w.r.d),e,u),u),u)},
o88(d,e,f,g){var x,w=null,v=new A.lgs(),u=v.$2(D.aWo(B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),D.aWo(B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w)),t=d.c
t.toString
t=B.jp(e.aGn(t),d.x,w,w)
x=d.c
x.toString
return B.h(B.a([u,v.$3$level(t,f.aGn(x),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
o8R(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=d.a.c,i=j.z.a[4],h=j.jq("maya")
j=i==null
x=!j&&h!=null
w=d.a.c.gj9()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lip(i),v),v.l("b4.E"))
w=d.c
w.toString
w=D.c7(w)
t=(w==null?$.c6():w).a
w=d.c
w.toString
w=D.c7(w)
s=(w==null?$.c6():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?k:w.gT()
q=(w==null?C.w:w).a1(1)
w=new A.lhS(d,i,s,x,t)
v=d.c
v.toString
v=D.c7(v)
v=D.eF(t,k,(v==null?$.c6():v).d.a.e)
p=d.a.c.b.b===H.ao?1:1.5
o=C.i.H(q,1,1.35)
p=B.eE(B.bd(D.iP(k,x?D.eF(t,t.y,8):D.ke(t,k,8)),12*o,AR.nt),new B.q(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.Q:t.w
m=y.p
n=G.B(B.a([p,new G.at(1,C.T,B.d(o,AS.mo,k,k,k,k,k,k,k,k,s.e.u(n),k,k,k,k,k),k)],m),C.h,k,C.b,C.j,8,k,k)
p=h==null?k:h.a
o=t.w
l=d.c
l.toString
l=N.bR(l)!==O.a9?C.ac:AP.iW
p=B.a([n,N.fr(new A.liq(x,d,h,s),k,C.dT,l,new F.aw(p,y.cb),k,new B.jK(o,t.r),y.d1)],m)
if(x)p.push(B.d(d.a.c.ca(h.d)+A.nnP(d)+new E.e(d.a.c.b.b).oD(i.a),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))
else{if(r!=null){n=r.a
n=n[1]===H.lk&&n[3]==="maya"}else n=!1
if(n){n=d.a.c
p.push(B.d(new E.e(n.b.b).lf(r,n.d0(r.a[3])),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))}p=B.h(p,C.k,k,C.b,C.j,4,C.c)
o=d.a
if(j)j=w.$1(o.c.a.e.$0())
else{j=o.c.jF(C.eD)
j=P.lr(new A.lir(w),d.a.c.a.e.$0(),j,y.k)}return new F.a6(new A.lit(d,u,new A.liM(x,d,q,u,s,t),x,new D.ft(v,new B.n(A6.JW,B.h(B.a([p,j],m),C.k,k,C.cQ,C.j,8,C.c),k),C.C,AQ.lj)),M.iR)},
o9a(d){var x,w=$.du(),v=B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0),u=d.a.c.jd(v),t=d.a.c.hC(v)
w=d.c
w.toString
w=D.c7(w)
if(w==null)w=$.c6()
x=d.c
x.toString
x=D.c7(x)
if(x==null)x=$.c6()
return new F.a6(new A.lkX(d,u,t,new A.lla(w.a,d,x.b)),null)},
o8l(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=d.a.c,m=n.z.a[4]
m=m==null?o:m.b
x=e.a
w=m===x
v=n.ca(e.d)
u=w?v+A.nnP(d)+new E.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
n=d.c
n.toString
n=D.c7(n)
t=(n==null?$.c6():n).a
n=y.O
m=d.a.c.b.b
s=e.b
r=B.d(E.aX(s,m),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=B.d(u,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=e.y
m=E.aX(s,m)
if(p)s=An.eh(o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,Ao.aQ,o,new B.aH(B.dk(o,o,t.w,o,C.kp,o,o,o,o,o,o,o,o,o,o,o,o,!0,o,o,o,o,o,o,o,o),y.aY))
else s=w?An.eh(o,o,o,o,o,o,o,o,new B.aH(t.Q,y.cE),o,o,o,o,o,o,o,o,o,o,o,o,Ao.aQ,o,o):o
return D.xY(p,!1,new F.aw("plan-"+x,n),new B.a4(!0,new D.Wq(p,C.m,!1,o,new F.aw("today-plan-lead-"+x,n)),o),new A.lgN(d,e),!1,m+", "+u,!1,s,q,r,o,o,o)},
mxc(d){var x=0,w=B.aq(y.l),v
var $async$mxc=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(D.nwP(),$async$mxc)
case 3:v=new A.bM4(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$mxc,w)},
mSY(d){return AK.Ae(new A.lNK(d),C.ac,null,C.ac,y.H)},
bUH:function bUH(d,e,f){this.c=d
this.d=e
this.a=f},
bUY:function bUY(){var _=this
_.e=_.d=$
_.c=_.a=null},
imJ:function imJ(d){this.a=d},
imL:function imL(d){this.a=d},
ing:function ing(d){this.a=d},
inh:function inh(d){this.a=d},
is_:function is_(d,e){this.a=d
this.b=e},
irE:function irE(d,e,f){this.a=d
this.b=e
this.c=f},
ipn:function ipn(d){this.a=d},
ipa:function ipa(d){this.a=d},
ipb:function ipb(d,e){this.a=d
this.b=e},
ipc:function ipc(d,e){this.a=d
this.b=e},
ipm:function ipm(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
inM:function inM(d,e){this.a=d
this.b=e},
inN:function inN(d,e){this.a=d
this.b=e},
ipd:function ipd(d,e){this.a=d
this.b=e},
ipe:function ipe(d,e){this.a=d
this.b=e},
ipg:function ipg(d,e){this.a=d
this.b=e},
iph:function iph(d,e){this.a=d
this.b=e},
ipi:function ipi(d,e){this.a=d
this.b=e},
ipj:function ipj(d,e){this.a=d
this.b=e},
ipk:function ipk(d,e){this.a=d
this.b=e},
ipl:function ipl(d){this.a=d},
de_:function de_(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
i1i:function i1i(d,e){this.a=d
this.b=e},
i1n:function i1n(d,e){this.a=d
this.b=e},
i1c:function i1c(d,e){this.a=d
this.b=e},
i1b:function i1b(d,e){this.a=d
this.b=e},
i1a:function i1a(d,e){this.a=d
this.b=e},
i0X:function i0X(d,e){this.a=d
this.b=e},
i0F:function i0F(d,e){this.a=d
this.b=e},
i0Y:function i0Y(d,e,f){this.a=d
this.b=e
this.c=f},
i0D:function i0D(d){this.a=d},
i0E:function i0E(d,e){this.a=d
this.b=e},
jWa:function jWa(d){this.a=d},
kYZ:function kYZ(d){this.a=d},
kYY:function kYY(d){this.a=d},
kYy:function kYy(d){this.a=d},
kYk:function kYk(d){this.a=d},
kY6:function kY6(d){this.a=d},
kXG:function kXG(d){this.a=d},
kXF:function kXF(d,e){this.a=d
this.b=e},
kXD:function kXD(){},
kXC:function kXC(d,e){this.a=d
this.b=e},
kWW:function kWW(d,e){this.a=d
this.b=e},
kXE:function kXE(d){this.a=d},
kSD:function kSD(d){this.a=d},
kU_:function kU_(){},
kWn:function kWn(d){this.a=d},
kUY:function kUY(d){this.a=d},
kWo:function kWo(d,e){this.a=d
this.b=e},
kUX:function kUX(d){this.a=d},
kWq:function kWq(d){this.a=d},
kUW:function kUW(){},
kWr:function kWr(d,e){this.a=d
this.b=e},
kUV:function kUV(d){this.a=d},
kWs:function kWs(d,e){this.a=d
this.b=e},
kUU:function kUU(d){this.a=d},
kWt:function kWt(d){this.a=d},
kWu:function kWu(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kUS:function kUS(d,e){this.a=d
this.b=e},
kNx:function kNx(d){this.a=d},
kNy:function kNy(d,e){this.a=d
this.b=e},
kNz:function kNz(d,e,f){this.a=d
this.b=e
this.c=f},
kNb:function kNb(d,e,f){this.a=d
this.b=e
this.c=f},
kNA:function kNA(d,e){this.a=d
this.b=e},
kMx:function kMx(d){this.a=d},
kMz:function kMz(){},
kMA:function kMA(d,e,f){this.a=d
this.b=e
this.c=f},
kM8:function kM8(d,e,f){this.a=d
this.b=e
this.c=f},
kMB:function kMB(d,e){this.a=d
this.b=e},
kMC:function kMC(d,e){this.a=d
this.b=e},
kNX:function kNX(d,e){this.a=d
this.b=e},
kTM:function kTM(d,e){this.a=d
this.b=e},
kTB:function kTB(d,e){this.a=d
this.b=e},
kTg:function kTg(d){this.a=d},
kT6:function kT6(d,e){this.a=d
this.b=e},
kTh:function kTh(d,e,f){this.a=d
this.b=e
this.c=f},
kSl:function kSl(d){this.a=d},
kQO:function kQO(d,e){this.a=d
this.b=e},
kQs:function kQs(d,e){this.a=d
this.b=e},
kQ0:function kQ0(d,e,f){this.a=d
this.b=e
this.c=f},
kPw:function kPw(d,e){this.a=d
this.b=e},
kOT:function kOT(d,e){this.a=d
this.b=e},
kPx:function kPx(d,e){this.a=d
this.b=e},
kOS:function kOS(d,e){this.a=d
this.b=e},
kPy:function kPy(d,e){this.a=d
this.b=e},
kOR:function kOR(d,e){this.a=d
this.b=e},
kPz:function kPz(d,e){this.a=d
this.b=e},
kOQ:function kOQ(d,e){this.a=d
this.b=e},
kQN:function kQN(d,e){this.a=d
this.b=e},
kQt:function kQt(d,e){this.a=d
this.b=e},
kQu:function kQu(d,e,f){this.a=d
this.b=e
this.c=f},
kQ1:function kQ1(d){this.a=d},
lFk:function lFk(d){this.a=d},
bkA:function bkA(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
d2C:function d2C(d,e,f,g){var _=this
_.b=d
_.c=e
_.d=f
_.a=g},
lN6:function lN6(d,e,f){this.a=d
this.b=e
this.c=f},
lME:function lME(d,e){this.a=d
this.b=e},
lN7:function lN7(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lMB:function lMB(d,e){this.a=d
this.b=e},
lMC:function lMC(d){this.a=d},
l9h:function l9h(d){this.a=d},
l9i:function l9i(d,e,f){this.a=d
this.b=e
this.c=f},
l8Z:function l8Z(d,e,f){this.a=d
this.b=e
this.c=f},
l3D:function l3D(d){this.a=d},
l3E:function l3E(d,e){this.a=d
this.b=e},
l3F:function l3F(d){this.a=d},
l2Y:function l2Y(d,e){this.a=d
this.b=e},
l2X:function l2X(d){this.a=d},
l9v:function l9v(d){this.a=d},
l4L:function l4L(d){this.a=d},
l4r:function l4r(d,e){this.a=d
this.b=e},
l4p:function l4p(d,e){this.a=d
this.b=e},
l4b:function l4b(d,e){this.a=d
this.b=e},
l52:function l52(d){this.a=d},
l8S:function l8S(d){this.a=d},
l8y:function l8y(d){this.a=d},
l8z:function l8z(d){this.a=d},
l8a:function l8a(){},
l6e:function l6e(d){this.a=d},
l5Y:function l5Y(d,e){this.a=d
this.b=e},
l6f:function l6f(d){this.a=d},
l5X:function l5X(d,e){this.a=d
this.b=e},
l6g:function l6g(d){this.a=d},
l5W:function l5W(d,e){this.a=d
this.b=e},
l6h:function l6h(d){this.a=d},
l5V:function l5V(d,e){this.a=d
this.b=e},
l6i:function l6i(d){this.a=d},
l6j:function l6j(d){this.a=d},
l5U:function l5U(d,e){this.a=d
this.b=e},
l6k:function l6k(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aQE:function aQE(d,e){this.c=d
this.a=e},
bVp:function bVp(){this.d=$
this.c=this.a=null},
iuQ:function iuQ(d){this.a=d},
iuw:function iuw(d){this.a=d},
iu2:function iu2(d,e){this.a=d
this.b=e},
iuv:function iuv(d){this.a=d},
iu3:function iu3(d,e){this.a=d
this.b=e},
iux:function iux(d){this.a=d},
iu1:function iu1(d,e){this.a=d
this.b=e},
lp4:function lp4(d){this.a=d},
lo7:function lo7(d){this.a=d},
lnu:function lnu(){},
lnv:function lnv(d){this.a=d},
lnw:function lnw(d){this.a=d},
lnx:function lnx(d,e){this.a=d
this.b=e},
lnz:function lnz(d,e){this.a=d
this.b=e},
lor:function lor(){},
lgs:function lgs(){},
lip:function lip(d){this.a=d},
liM:function liM(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
ljm:function ljm(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
liY:function liY(d){this.a=d},
lj3:function lj3(d){this.a=d},
lj_:function lj_(d){this.a=d},
liP:function liP(d){this.a=d},
liZ:function liZ(d,e,f){this.a=d
this.b=e
this.c=f},
lj0:function lj0(d,e){this.a=d
this.b=e},
lj1:function lj1(d,e){this.a=d
this.b=e},
lhS:function lhS(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
liq:function liq(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lir:function lir(d){this.a=d},
lit:function lit(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lla:function lla(d,e,f){this.a=d
this.b=e
this.c=f},
lkX:function lkX(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lgN:function lgN(d,e){this.a=d
this.b=e},
UF:function UF(d,e,f){this.c=d
this.d=e
this.a=f},
ddJ:function ddJ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
i_M:function i_M(){},
djj:function djj(d,e,f){this.c=d
this.d=e
this.a=f},
ig2:function ig2(d,e,f){this.a=d
this.b=e
this.c=f},
dcX:function dcX(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
bmW:function bmW(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lBl:function lBl(){},
lB4:function lB4(d){this.a=d},
lAJ:function lAJ(d){this.a=d},
lAK:function lAK(d){this.a=d},
lAL:function lAL(d){this.a=d},
lC0:function lC0(d,e){this.a=d
this.b=e},
lzK:function lzK(d){this.a=d},
lzq:function lzq(d){this.a=d},
lzt:function lzt(d){this.a=d},
lzr:function lzr(d){this.a=d},
lzs:function lzs(d){this.a=d},
e3b:function e3b(d,e){this.c=d
this.a=e},
bM4:function bM4(d,e){this.c=d
this.a=e},
e3_:function e3_(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
krx:function krx(d){this.a=d},
kry:function kry(d){this.a=d},
krz:function krz(d){this.a=d},
krv:function krv(d){this.a=d},
krw:function krw(d){this.a=d},
kru:function kru(d,e){this.a=d
this.b=e},
krt:function krt(d){this.a=d},
krs:function krs(d){this.a=d},
lNK:function lNK(d){this.a=d},
cfq:function cfq(d,e){this.c=d
this.a=e},
aj0(d,e,f,g,h){return new D.Qd(d,h,e,g,f,null)},
mHm(d,e,f,g,h,i,j){return new D.Qf(g,i,j,d,h,!0,e,null,null,f,null)}},L,D,K,Au,Y,F,A4,A5,A6,A7,Av,V,Aw,Ax,Ay,Az,AA,A8,AB,AC,AD,AE,AF,AG,AH,W,AI,Z,AJ,A9,AK,A_,AL,E,P,AM,X,M,R,A0,Aa,AN,Ab,H,AO,AP,Ac,Ad,S,Ae,Af,A1,AQ,Ag,AR,AS,Ah,AT,AU,N,AV,T,Q,AW,AX,AY,AZ,B_,Ai,B0,Aj,Ak,B1,O,G,B2,I,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Al,Bc,Am,Bd,Be,Bf,Bg,A2,A3,Bh,Bi,U,Bj,Bk,Bl,An,Ao
J=c[1]
B=c[0]
C=c[2]
Ap=c[1010]
Aq=c[1011]
Ar=c[1013]
As=c[572]
At=c[160]
A=a.updateHolder(c[34],A)
L=c[1019]
D=c[59]
K=c[630]
Au=c[1022]
Y=c[362]
F=c[352]
A4=c[1028]
A5=c[1021]
A6=c[1030]
A7=c[1020]
Av=c[1029]
V=c[1026]
Aw=c[925]
Ax=c[1032]
Ay=c[1027]
Az=c[1031]
AA=c[1018]
A8=c[1025]
AB=c[1033]
AC=c[1034]
AD=c[890]
AE=c[399]
AF=c[776]
AG=c[1024]
AH=c[1035]
W=c[351]
AI=c[984]
Z=c[410]
AJ=c[726]
A9=c[588]
AK=c[345]
A_=c[384]
AL=c[1023]
E=c[240]
P=c[230]
AM=c[176]
X=c[304]
M=c[948]
R=c[186]
A0=c[273]
Aa=c[443]
AN=c[212]
Ab=c[320]
H=c[945]
AO=c[507]
AP=c[641]
Ac=c[343]
Ad=c[447]
S=c[211]
Ae=c[951]
Af=c[170]
A1=c[203]
AQ=c[980]
Ag=c[680]
AR=c[977]
AS=c[978]
Ah=c[979]
AT=c[736]
AU=c[346]
N=c[338]
AV=c[166]
T=c[326]
Q=c[363]
AW=c[209]
AX=c[976]
AY=c[954]
AZ=c[953]
B_=c[955]
Ai=c[250]
B0=c[375]
Aj=c[875]
Ak=c[301]
B1=c[202]
O=c[355]
G=c[350]
B2=c[263]
I=c[372]
B3=c[228]
B4=c[222]
B5=c[975]
B6=c[201]
B7=c[964]
B8=c[965]
B9=c[308]
Ba=c[153]
Bb=c[989]
Al=c[981]
Bc=c[982]
Am=c[490]
Bd=c[994]
Be=c[987]
Bf=c[529]
Bg=c[627]
A2=c[997]
A3=c[998]
Bh=c[999]
Bi=c[210]
U=c[604]
Bj=c[158]
Bk=c[167]
Bl=c[959]
An=c[310]
Ao=c[374]
A.cr5.prototype={
h(d){var x,w,v,u,t,s,r,q=null,p=D.c7(d)
if(p==null)p=$.c6()
x=p.a
w=new X.w(B.a([null,p.cv],y.L),C.m)
v=w.gO()
u=v==null?q:v
if(u==null){v=x.dx.v(0,this.d)
v.toString
u=v}t=D.Ml(w,36)
v=D.hw(D.eF(x,u,t*0.36),p,w,A9.aq,q)
s=w.gap()
if(s==null)s=t*0.5
r=w.gP()
if(r==null)r=x.j8(u)
return B.bd(new D.ft(v,B.Q(B.bs(this.c,new B.bb(s,q,q,q,q,r,q,q,q)),q,q),C.C,q),t,q)}}
A.crA.prototype={
h(d){var x,w,v,u,t,s,r=this,q=null,p=D.c7(d)
if(p==null)p=$.c6()
x=p.a
w=new A.eHX(p)
v=B.S(d,C.z)
v=v==null?q:v.gT()
u=Math.max(0,w.$1(v==null?C.w:v)-w.$1(C.w))
w=p.c
w=Math.max(16,48+w.b*w.c)
t=w+u
s=new X.w(B.a([null,p.aG],y.L),C.m).gG()
v=r.e
return D.aiX(N.pz(q,!1,new A.eHU(r,p,t,!0,x),new A.eHV(p,s,x),q,r.d,q,new A.eHW(!0,t,w-12+u,x,p,s),v,!1,r.c),!0,q,q,r.x,q,q,q,q,v)}}
A.cqZ.prototype={
h(d){var x,w,v,u,t,s,r=null,q=D.c7(d)
if(q==null)q=$.c6()
x=B.a([null,q.cM],y.L)
w=B.af(y.C)
w.E(0,A_.aa)
v=new X.w(x,w)
u=q.b.f.I(v.gG())
t=v.V(d.q(y.I).w)
if(t==null)t=new B.ag(16,8,16,0)
s=B.d(this.f,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(s!=null)return new B.n(t,B.J(r,r,r,D.nR(s,u.u(q.a.ax),new A.eFm(),r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)
return C.an}}
A.bUH.prototype={
p(){return new A.bUY()}}
A.bUY.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aX(x.as.b.b,w)
v=this.d=new G.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
giW(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aX(x.as.b.c,w)
v=this.e=new G.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
m(){var x=this.gee(),w=$.a3()
x.k1$=w
x.id$=0
x=this.giW()
x.k1$=w
x.id$=0
this.R()},
ces(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jO(u.d).length===0)return D.Wp(D.aj5(C.aE,AA.wO,v,K.E4,B.d(new E.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)),v,v,v)
u=w.c
u.toString
x=D.c7(u)
if(x==null)x=$.c6()
u=w.a
return new P.qY(u.c.a.c,u.d,new A.imJ(x),new A.imL(w),M.lf,v)},
b3A(){return new B1.tm(new A.ing(this),new A.inh(this),null)},
cf(){var x=0,w=B.aq(y.H),v=this
var $async$cf=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cK(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fi(null)
return B.ao(null,w)}})
return B.ap($async$cf,w)},
h(d){return new B.bu(new A.is_(this,d),null,this.a.c.a.c,null)}}
A.de_.prototype={
h(d){var x=this,w=null
return D.xY(w,!1,w,w,new A.i1i(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,x.c.fV(x.e))}}
A.bkA.prototype={
h(d){var x,w,v,u,t=null,s=D.c7(d),r=(s==null?$.c6():s).a
s=this.c
x=this.d
w=s?0:-72
v=x?0:-72
u=D.c7(d)
w=B.dF(v,new D.ft(D.eF(r,t,(u==null?$.c6():u).d.a.e),t,C.C,t),t,t,0,0,w,t)
v=y.p
u=B.a([],v)
if(!s)u.push(L.bnR)
u.push(this.e)
return B.e7(new B.ad(C.N,t,C.a0,C.C,B.a([w,B.bs(B.h(u,C.k,t,C.b,C.f,0,C.c),new B.bb(t,t,t,t,t,r.w,t,t,t))],v),t),C.n,new A.d2C(s,x,72,t))}}
A.d2C.prototype={
jy(d){var x=this.d,w=-x,v=this.b?w:0,u=d.b
if(this.c)u+=x
return new B.C(w,v,d.a+x,u)},
jZ(d){return d.b!==this.b||d.c!==this.c||d.d!==this.d}}
A.aQE.prototype={
p(){return new A.bVp()}}
A.bVp.prototype={
gcc(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.du()
v=P.ut(x.i(0,B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gcc()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bu(new A.iuQ(this),null,this.gcc(),null)}}
A.UF.prototype={
aGn(d){var x,w,v,u,t,s,r,q,p,o,n=D.c7(d)
if(n==null)n=$.c6()
x=this.d
w=B.hQ(x)
v=w instanceof D.Fi&&w.e!=null?64:20
u=D.c7(d)
if(u==null)u=$.c6()
u=D.eF(n.a,null,u.d.a.e)
t=y.p
s=B.a([],t)
for(x=F.a_(x,0,y.l),r=J.P(x.a),x=x.b,q=new F.a0(r,x);q.B();){p=q.c
p=p>=0?new B.v(x+p,r.gF()):B.M(B.X())
o=B.a([],t)
if(p.a>0)o.push(new D.Qa(v,20,null))
o.push(p.b)
C.d.D(s,o)}return new D.ft(u,B.h(s,C.k,null,C.b,C.f,0,C.c),C.C,this.a)},
h(d){var x=null
return D.Wu(this.d,x,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.ddJ.prototype={
h(b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8=null,a9=D.c7(b0)
if(a9==null)a9=$.c6()
x=a9.a
w=$.du()
v=B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.i_M())
s=t<=0?60:C.i.a3(N.Sm(1,!0,t/60,0,0,2).d*60)
r=D.c7(b0)
r=D.eF(x,a8,(r==null?$.c6():r).d.a.e)
q=this.c
p=a9.b.r
o=x.w
n=B.d(q.aZ(s),a8,a8,a8,a8,a8,a8,a8,a8,a8,p.u(o),a8,a8,a8,a8,a8)
m=y.p
l=B.a([],m)
for(u=F.a_(u,0,y.q),k=J.P(u.a),u=u.b,j=new F.a0(k,u),i=y.O,h=this.e,g=x.r,f=q.a===H.ao,e=w.a,d=w.b,w=w.c;j.B();){a0=j.c
a0=a0>=0?new B.v(u+a0,k.gF()):B.M(B.X())
a1=a0.a
a2=a0.b
a0=B.U(B.am(v),B.au(v),B.aF(v)+a1,0,0,0,0)
a0=q.gct()[B.b7(a0)-1]
a3=q.aZ(a2)
a4=""+a1
a5=B.U(B.am(v),B.au(v),B.aF(v)+a1,0,0,0,0)
a5=a5.a===e&&a5.b===d&&a5.c===w
if(h){a6=B.U(B.am(v),B.au(v),B.aF(v)+a1,0,0,0,0)
a6=(f?H.ci[B.b7(a6)-1]:q.gct()[B.b7(a6)-1])[0]}else{a6=B.U(B.am(v),B.au(v),B.aF(v)+a1,0,0,0,0)
a6=f?H.ci[B.b7(a6)-1]:q.gct()[B.b7(a6)-1]}a7=B.U(B.am(v),B.au(v),B.aF(v)+a1,0,0,0,0)
a4=B.h(B.a([new G.bo(1,C.a8,new A.djj(a2/s,a5,new F.aw("today-day-slot-"+a4,i)),a8),new B.N(a6,a8,p.u(a7.a===e&&a7.b===d&&a7.c===w?g:o),a8,a8,a8,a8,a8,a8,a8,1,a8,a8,a8,a8,a8,new F.aw("today-day-label-"+a4,i))],m),C.h,a8,C.b,C.j,6,C.c)
l.push(new G.bo(1,C.a8,new B.df(new B.h4(a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a0+", "+a3,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,C.o,a8,a8,a8,a8),!1,!1,a8,!0,!1,a4,a8),a8))}return new D.ft(r,new B.n(Ag.eT,B.h(B.a([n,G.R(G.B(l,C.k,A2.Ap,C.b,C.j,0,a8,a8),1)],m),C.k,a8,C.b,C.j,4,C.c),a8),C.C,M.iS)}}
A.djj.prototype={
h(d){var x=null,w=D.c7(d),v=(w==null?$.c6():w).a
return B.Q(new B.u(16,x,new F.a6(new A.ig2(this,v,this.d?v.Q:AV.rr(v.y,B.a([v.f],y.bT),3.1)),x),x),x,x)}}
A.dcX.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=D.c7(d)
if(q==null)q=$.c6()
x=q.a
w=s.d
v=w||s.e?D.ckw(x):x.f
u=D.c7(d)
v=D.eF(x,v,(u==null?$.c6():u).d.a.d-4).jB(0.25)
t=v.cqI(w?0.25:0,0)
v=B.a([G.R(B.d(s.c,r,r,r,r,r,r,r,r,r,q.b.d.u(x.r),r,r,r,r,r),1)],y.p)
if(w){w=s.f?A7.azU:A7.azy
v.push(B.b2(w,r,r,x.Q,r,r,r,r,r,r,r,16,r,r))}return D.iP(new B.n(C.dA,G.B(v,C.h,r,C.b,C.j,8,r,r),r),t)}}
A.bmW.prototype={
gfq(){var x=this.d
return x===$?this.d=AM.Af(new A.lBl()):x},
m(){var x=this.e
x.k1$=$.a3()
x.id$=0
this.R()},
cK(){var x=0,w=B.aq(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cK=B.ar(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghZ())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(D.cl5(new A.lB4(r),p,y.y),$async$cK)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jH()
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
return B.ap($async$cK,w)},
bA(d){return this.bjx(d)},
bjx(d){var x=0,w=B.aq(y.H),v,u=this,t
var $async$bA=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cK(),$async$bA)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fi(null)
x=6
return B.ae($.aE.gpB(),$async$bA)
case 6:case 5:if(u.c!=null)u.a.c.fg(d)
case 1:return B.ao(v,w)}})
return B.ap($async$bA,w)},
dz(d){return this.cCz(d)},
cCz(d){var x=0,w=B.aq(y.H),v=this,u,t
var $async$dz=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cK(),$async$dz)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fi(d)
return B.ao(null,w)}})
return B.ap($async$dz,w)},
hz(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===H.dd){w=w.as
w=(w==null?null:w.ghZ())===!0&&x.a.c.jH()}else w=v
else w=v
else w=v
if(w){AN.wP()
w=x.gfq()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
D.mzE(w,new E.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eo(){var x=0,w=B.aq(y.H),v=this,u
var $async$eo=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bA(H.bk),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===H.bk){u=v.a.c
u.fg(H.bk)
u.CW=0
u.W()}return B.ao(null,w)}})
return B.ap($async$eo,w)},
ic(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=new E.e(n.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.u)
for(v=0;v<4;++v){u=H.bK[v]
t=new E.e(p.a.c.b.b)
s=u.a
w.push(new D.Mj([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],new A.lC0(p,u),new B.c1(A5.r8[s],o,o,o,o,o,o,o,o,o,o,o,o,o),o))}t=new E.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
s=B.b2(U.fy,o,o,o,o,o,o,o,o,o,o,o,o,o)
w.push(new D.Mj(t,A.l4E(p),s,o))
w.push(new D.Mj(new E.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.gis(),B.b2(AX.ok,o,o,o,o,o,o,o,o,o,o,o,o,o),o))
t=p.a.c
if(t.as!=null){t=new E.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=B.b2(U.cU,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=p.c
r.toString
q=R.eC()
w.push(new D.Mj(t,p.gij(),s,A0.io(r,new B.cF(C.cX,!R.eC(),!1,!1,q,C.aO),!0)))}D.nBR(x,w,n)},
giM(){var x,w=new E.e(this.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=R.eC()
return D.Fh(Am.jI,null,this.glc(),null,w+"  "+A0.io(v,new B.cF(C.f9,!R.eC(),!1,!1,x,C.aO),!0))},
kc(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b2(Au.Fs,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new E.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new E.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=D.Wp(D.aj5(B.a([D.kG(B.d(N.T(u).gi0(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Al.uU,!1,s,r.ge_())],y.p),x,w,K.ajk,v),s,s,s)
r=v
break
case 0:r=new E.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(L.ecO)
r=B.J(s,s,s,D.Wu(x,s,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bu(new A.lzK(this),null,this.a.c,null)}}
A.e3b.prototype={
h(d){var x,w,v=null,u="Stint",t=D.c7(d)
if(t==null)t=$.c6()
x=t.a
w=B.bd(new D.ft(D.eF(x,x.y,18),B.Q(B.b2(B8.qO,v,v,x.z,v,v,v,v,v,v,v,19,v,v),v,v),C.C,v),36,v)
if(!this.c)return B.J(v,v,v,w,!1,v,v,v,v,v,!1,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
return B.J(v,v,v,G.B(B.a([w,new G.at(1,C.T,B.d(u,v,v,v,v,v,v,v,v,v,t.b.c.u(x.r),v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bM4.prototype={
p(){return new A.e3_(new B.ak(null,y.t))}}
A.e3_.prototype={
gfG(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oY()
w=P.uN(x,v.a.c,$.nHt())
w.dn()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfG().m()
this.R()},
h(d){return new B.bu(new A.krx(this),null,this.gfG().b,null)}}
A.cfq.prototype={
p(){var x=null,w=y.cl
return new A.bmW(new G.cA(I.bu,$.a3()),new B.ak(x,y.r),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
var z=a.updateTypes(["~(k7)","a1p(c)","y(h5)","~()","bI<~>()","ex(c,E)","a6()","L3(c)","zR(c)","b8(c,cA,~()?)","a6(c,b?)","kj<m>(c,E)","aiZ<~>(b(c))","Qd(c)","ki<a8?>(c,b?)","j_(c,ju)","aWc()","zX(c,E)","bkA(c,x)","aiY(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,dZ?,m,+(m,m,m,m)),y,jb))","Ww(c,~(),y)","aWj(c)","fj(c)","~(en)","~(em)","hr(c,E)","hr(c)","~(ep)","aQE(c)","ho(c,b?)","~(eg)","m(r,fq)","~(eD?)","UF(c,iD<aW>)","~(bW)","aj6(c,e0)","t(c,bW,W<V>)","b(m,m,m,vL)","ft(c,E)","~(eD)","a1v(b)","zR(c,E)","aiU(c,b?)","Hg(dJ)","~(eQ)"])
A.eHX.prototype={
$1(d){var x=null,w=B.cv(x,x,x,x,B.bc(x,x,x,x,x,x,x,x,x,this.a.b.d,"0"),C.W,C.U,x,d,C.Q),v=w.kg().gaX()
w.m()
return v},
$S:564}
A.eHU.prototype={
$3(d,e,f){var x,w,v,u=this,t=null,s=u.b,r=B.a([null,s.aG],y.L),q=y.C,p=B.aU(e,q),o=u.a.x==null
if(o)x=N.c9(d)
else x=!0
if(x)p.E(0,A_.aa)
w=new X.w(r,p)
r=D.pT(w,B.dl(u.c,t))
p=e.k(0,C.H)
q=B.aU(e,q)
if(o)o=N.c9(d)
else o=!0
if(o)q.E(0,A_.aa)
o=w.gO()
s=D.hw(D.Pg(s,q,w.gad(),o,t),s,w,A9.aq,t)
o=w.V(d.q(y.I).w)
q=o==null?C.cT:o
o=G.R(new B.a7(C.F,t,t,f,t),1)
x=w.gap()
if(x==null)x=18
v=u.e
return new B.t(r,new D.Wy(s,!p,new B.n(q,G.B(B.a([o,Aa.aC,D.pJ(d,AL.ew,u.d?v.w:v.x,x),Aa.aC],y.p),C.h,t,C.b,C.j,0,t,t),t),t),t)},
$S:418}
A.eHV.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.d.I(this.b).u(this.c.w),x,x,x,x,x)},
$S:58}
A.eHW.prototype={
$2(d,e){var x=this,w=null,v=e.d.k(0,C.t),u=x.a,t=u?C.b6:C.a2,s=N.bh(d),r=x.d,q=v?D.mSx(r,C.m,w).kT(10):D.eF(r,w,10).jB(0.25).bbp(r.d.C(0),0,0,0),p=x.e.b.d.I(x.f)
if(!u)u=r.x
else u=e.c?r.w:r.r
return B.c0(new B.t(new B.E(s.a.a,1/0,0,1/0),new B.u(w,x.b,B.Q(new B.u(w,x.c,D.iP(new B.n(C.cC,B.Q(B.d(e.b,w,w,w,w,w,w,w,w,w,p.cF(u,Y.a4),w,w,w,w,w),w,1),w),q),w),w,1),w),w),t,w,w,w,w,w,!0)},
$S:z+15}
A.eFm.prototype={
$2(d,e){var x=null
return B.d(d,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x)},
$S:26}
A.imJ.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.e.u(w.a.w),C.a1,x,x,x,x)},
$S:58}
A.imL.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.aX(t[5],u)
x=t[2]
w=x==="maya"?O.cw:O.fa
x=v.d0(x)
v=t[0]
return D.nLX(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.ing.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mn(x.d,d)},
$S:1}
A.inh.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return G.B(B.a([G.R(D.bt_(e,!0,x,x,x,x,x,x,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,x,x,x,!1,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,I.bg,x),1),D.Fh(AI.pV,x,f,x,new E.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.co,x,C.b,C.j,8,x,x)},
$S:z+9}
A.is_.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bu(new A.irE(x,v,this.b),null,v,null)},
$S:11}
A.irE.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2=this.a,a3=this.b,a4=a2.a.c.a.c.jO(a3.b.a),a5=a2.a.c.a.c.x===H.h7,a6=B.a2(this.c,C.ab,y.w).w.a.a>=600,a7=a3.b,a8=a3.c?a3.js(new E.e(a2.a.c.a.c.b.b)):C.dI,a9=a2.a,b0=a9.c,b1=D.aWv(C.aE,a2.git(),B.d(new E.e(b0.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h))
if(a5){b0=a6?h:a2.b3A()
x=b0
b0=a9
a9=x}else{a9=b0.c
a9.toString
b0=R.eC()
b0=A0.io(a9,new B.cF(C.cX,!R.eC(),!1,!1,b0,C.aO),!0)
a9=a3.ghZ()?a2.a.c.gij():h
w=a2.a
b0=D.mHq(D.Jz(!1,B.d(new E.e(w.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),AG.p4,h,a9),b0)
a9=b0
b0=w}b0=b0.c.a.c
w=b0.x
b0=b0.b.b
v=y.p
b0=B.a([D.mHo(new A.ipa(a2),w.a,B.a([B.d(new E.e(b0).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new E.e(b0).pW(a4.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a5){a3=B.a([a2.ces()],v)
if(a6)a3.push(a2.b3A())
C.d.D(b0,a3)}else{w=D.eHB(B.d(a7.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.b2(A8.azW,h,h,h,h,h,h,h,h,h,h,h,h,h),K.AT)
u=new E.e(a2.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=D.bt_(a2.gee(),!0,h,a8.v(0,"title"),h,h,h,h,h,h,h,u,h,1,h,new A.ipb(a2,a3),h,h,!1,h,h,I.bg,h)
t=new E.e(a2.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=D.mHp(a2.giW(),h,h,t,7,3,new A.ipc(a2,a3))
s=new E.e(a2.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=D.n0K($.du(),a8.v(0,"due"),r,s,q,a3.gqV(),a7.f)
s=D.cqY(B.d(new E.e(a2.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
r=C.q.H(a7.r,5,480)
r=B.a([s,new B.a7(C.F,h,h,D.n0T(480,5,new A.ipd(a3,a7),new E.e(a2.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),5,r,112),h)],v)
p=a8.v(0,"estimate")
if(p!=null)r.push(new A.cqZ(p,h))
s=B.h(r,C.k,h,C.b,C.j,8,C.c)
r=a2.a.c.a.c.b.b
o=D.cqY(B.d(new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
r=new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.T)
for(m=y.D,l=0;l<3;++l){k=M.jc[l]
j=new E.e(a2.a.c.a.c.b.b)
n.push(new D.Dz(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=B.h(B.a([o,D.mHl(!0,new A.ipe(a3,a7),n,a7.w,r,y.W)],v),C.k,h,C.b,C.j,8,C.c)
o=D.cqY(B.d(new E.e(a2.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
n=B.a([],v)
for(m=a7.x.a,l=0;l<3;++l){i=H.hU[l]
j=new E.e(a2.a.c.a.c.b.b)
n.push(new D.aiW(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.ipg(a3,i),h))}o=B.h(B.a([o,Ak.i4(n,I.au,8,8)],v),C.v,h,C.b,C.j,8,C.c)
n=a2.a.c.a.c.b.b
m=a7.y
j=a7.z
n=B.a([D.xY(m,!1,h,h,new A.iph(a3,a7),!1,h,!1,h,h,B.d(new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,new B.a4(!0,new B.fV(!0,D.n0G(new A.ipi(a3,a7),h,m),h),h),h),D.xY(h,!1,h,h,new A.ipj(a3,a7),!1,h,!1,h,h,B.d(new E.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),j,new B.a4(!0,new B.fV(!0,D.n11(new A.ipk(a3,a7),h,j),h),h),h)],v)
if(j){m=a2.a.c.a.c.b.b
n.push(new A.de_(new E.e(m),new E.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a7.Q,new A.ipl(a3),h))}C.d.D(b0,B.a([new B.a7(C.F,h,h,w,h),u,t,new F.a6(new A.ipm(a2,a7,a8,a3),h),q,s,r,o,D.Wu(n,h,h)],v))}return G.pY(!1,A.aj0(B.h(b0,C.k,h,C.b,C.j,20,C.c),a9,!1,!0,b1),new A.ipn(a2),y.X)},
$S:z+14}
A.ipn.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.ipa.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=Be.ly[d]
x.W()
return null},
$S:2}
A.ipb.prototype={
$1(d){return this.b.pi(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ipc.prototype={
$1(d){return this.b.pd(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ipm.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a1(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new E.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=y.s
s=B.a([],t)
for(r=0;r<3;++r)s.push(H.bl[r].a)
q=m.c
p=m.d
o=y.N
s=D.mHg(x.a.c.a.c.gl0(),q.v(0,"project"),l,v,new A.inM(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new E.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new E.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(H.bT[r].a)
return G.bf(I.K,B.a([new B.u(k,l,s,l),new B.u(k,l,D.mHg(x.a.c.a.c.gkZ(),q.v(0,"assignee"),v,n,new A.inN(p,u),t,!0,u.e,o),l)],y.p),I.au,C.y,I.K,20,16,l)},
$S:z+5}
A.inM.prototype={
$1(d){var x=this.a
x.b=this.b.oV(d)
x.W()
return null},
$S:1}
A.inN.prototype={
$1(d){var x=this.a
x.b=this.b.oS(d)
x.W()
return null},
$S:1}
A.ipd.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oT(C.i.a3(d))
x.W()}},
$S:92}
A.ipe.prototype={
$1(d){var x=this.a
x.b=this.b.oU(d)
x.W()
return null},
$S:z+27}
A.ipg.prototype={
$1(d){return this.a.nS(this.b)},
$S:3}
A.iph.prototype={
$0(){var x=this.a,w=this.b
x.b=w.ns(!w.y)
x.W()
return null},
$S:0}
A.ipi.prototype={
$1(d){var x=this.a
x.b=this.b.ns(d===!0)
x.W()
return null},
$S:25}
A.ipj.prototype={
$0(){var x=this.a,w=this.b
x.b=w.nJ(!w.z)
x.W()
return null},
$S:0}
A.ipk.prototype={
$1(d){var x=this.a
x.b=this.b.nJ(d)
x.W()
return null},
$S:3}
A.ipl.prototype={
$1(d){var x=this.a
x.b=x.b.oW(d)
x.W()
return null},
$S:2}
A.i1i.prototype={
$0(){return this.biC()},
biC(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:r={}
q=v.a
p=q.e
r.a=new N.eD(C.q.cs(p,60),C.q.a6(p,60),0)
p=new A.i1n(r,q)
u=v.b
t=y.aX
x=B.a2(u,C.ab,y.w).w.a.a<600?2:4
break
case 2:x=5
return B.ae(D.mVS(p,u,new A.i0X(r,q),q.d,t),$async$$0)
case 5:x=3
break
case 4:x=6
return B.ae(D.cl5(new A.i0Y(r,q,p),u,t),$async$$0)
case 6:case 3:s=e
if(s!=null&&u.e!=null)q.f.$1(s.a*60+s.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.i1n.prototype={
$1(d){return new Ai.fj(new A.i1c(this.a,this.b),null)},
$S:7}
A.i1c.prototype={
$2(d,e){var x=this.a
return B.Q(D.n13(1,new A.i1b(x,e),this.b.d,x.a),null,null)},
$S:546}
A.i1b.prototype={
$1(d){return this.b.$1(new A.i1a(this.a,d))},
$S:z+39}
A.i1a.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.i0X.prototype={
$1(d){var x=null
return D.Jz(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.i0F(this.a,d))},
$S:z+8}
A.i0F.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x)
return null},
$S:0}
A.i0Y.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return D.bsx(B.a([new D.B0(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.i0D(d),!1,!1),new D.B0(B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.i0E(this.a,d),!0,!1)],y.i),u,v)},
$S:z+1}
A.i0D.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.i0E.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x)
return null},
$S:0}
A.jWa.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aZ(C.i.a3(d))},
$S:4}
A.kYZ.prototype={
$1(d){var x=this.a.f.gba()
return x==null?null:x.iQ()},
$S:90}
A.kYY.prototype={
$1(d){return A.mSY(new A.kYy(this.a))},
$S:97}
A.kYy.prototype={
$1(d){var x=this.a
return new B.bu(new A.kYk(x),null,x.a.c,null)},
$S:136}
A.kYk.prototype={
$2(d,e){return new F.a6(new A.kY6(this.a),null)},
$S:z+10}
A.kY6.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return S.wk(new A.kXC(w,x),new A.kXD(),new A.kXE(w),new A.kXF(w,x),462,new A.kXG(w),v,null,y.N)},
$S:z+11}
A.kXG.prototype={
$1(d){if(d==null)this.a.a.c.fi(null)},
$S:62}
A.kXF.prototype={
$1(d){var x=this.a
return x.gfq().rZ(A.o5D(x),this.b)},
$S:7}
A.kXD.prototype={
$1(d){return D.mHj(d,null,y.H)},
$S:z+12}
A.kXC.prototype={
$2(d,e){var x=this.a
return x.gfq().rP(new F.a6(new A.kWW(e,x),null),this.b)},
$S:87}
A.kWW.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bUH(this.b,x,new F.aw(x,y.O))}return x},
$S:10}
A.kXE.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=D.aWv(C.aE,v,B.d(new E.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===M.es&&t.gjx().length!==0
x=B.b2(B7.uP,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new E.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.aj0(A.obA(B2.pG(D.aj5(C.aE,x,B.d(new E.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),K.E4,w),!1,!1,!1,t)),v,!1,!1,s)},
$S:z+13}
A.kSD.prototype={
$0(){return A.nmJ(this.a)},
$S:0}
A.kU_.prototype={
$1(d){return d.lk()},
$S:z+0}
A.kWn.prototype={
$1(d){var x=this.a.a.c
new A.kUY(d).$1(x.c)
x.W()
return null},
$S:1}
A.kUY.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.kWo.prototype={
$1(d){var x,w=null,v=this.a,u=A.o5d(v),t=this.b,s=t.gj6(),r=v.a
if(s===0)t=new E.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new E.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(s).dI(t.gj6())+")"}u=D.kG(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),V.Fy,!1,w,u)
t=v.a.c
s=t.e
r=B.b2(s?U.eh:Ay.tf,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,D.kG(B.d(s?new E.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.kUX(v))]
return Af.tH(C.d.gai(x),w,w,8,C.d.gb7(x),12)},
$S:z+7}
A.kUX.prototype={
$0(){return this.a.a.c.pk()},
$S:0}
A.kWq.prototype={
$1(d){var x=this.a.a.c
new A.kUW().$1(x.c)
x.W()
return null},
$S:3}
A.kUW.prototype={
$1(d){return d.a=M.fo},
$S:z+0}
A.kWr.prototype={
$1(d){var x=this.a.a.c
new A.kUV(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.kUV.prototype={
$1(d){return d.d=d.d.e3(B.cs([this.a],y.X))},
$S:z+0}
A.kWs.prototype={
$1(d){var x=this.a.a.c
new A.kUU(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.kUU.prototype={
$1(d){return d.e=d.e.e3(B.cs([this.a],y.X))},
$S:z+0}
A.kWt.prototype={
$0(){return this.a},
$S:z+16}
A.kWu.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=(e.b-1080)/2,r=u.a
if(s>r)r=s
x=B.aL(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(D.aWo(B.d(new E.e(u.f.a.c.b.b).oz(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return B9.tn(0,t,C.n,t,C.u,t,I.h6,t,t,t,!1,t,C.x,!1,B.a([new G.D1(new B.K(r,24,r,32+u.b.r.d),new Ba.Oq(B.a([new Bi.oa(B.h(x,C.k,t,C.b,C.j,16,C.c),t),Bj.L2(new A.kUS(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+17}
A.kUS.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.bkA(e===0,e===x.length-1,A.o4D(this.b,w),new F.aw("task-slab-row-"+w.a,y.O))},
$S:z+18}
A.kNx.prototype={
$1(d){return d.a===this.a.e},
$S:104}
A.kNy.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mG(v.a):x.dz(v)},
$S:0}
A.kNz.prototype={
$0(){var x=this.a,w=this.b
return A.bls(x,w,new A.kNb(x,w,this.c))},
$S:0}
A.kNb.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c.y)},
$S:0}
A.kNA.prototype={
$0(){return A.nmy(this.a,this.b)},
$S:0}
A.kMx.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.kMz.prototype={
$1(d){return d.y},
$S:z+2}
A.kMA.prototype={
$0(){var x=this.a,w=this.b
return A.bls(x,w,new A.kM8(x,w,this.c))},
$S:0}
A.kM8.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c)},
$S:0}
A.kMB.prototype={
$0(){return A.e8p(this.a,this.b)},
$S:0}
A.kMC.prototype={
$0(){return A.nmy(this.a,this.b)},
$S:0}
A.kNX.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.cr4(AF.nK,null,e,null,w+(x===H.ao?"\u060c ":" \xb7 ")+this.b)},
$S:z+20}
A.kTM.prototype={
$0(){var x=this.a,w=x.a.c.p0(this.b),v=x.gfq(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
D.mzE(v,new E.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new E.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.kTB(x,w))},
$S:0}
A.kTB.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pg(this.b)
x.z=w.giY()
x.W()
return null},
$S:0}
A.kTg.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=F.a_(H.bl,0,y.P),w=J.P(x.a),x=x.b,v=new F.a0(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.X())
t.a=null
r=s.b
t.a=r
s=L.TL[C.q.a6(s.a,5)]
p.push(new D.Fi(new B.N(E.aX(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.cr5(Aw.BP,s,q),q,q,new A.kT6(t,d),!1,q,q,q,!1,q,q,q))}return D.Wu(p,q,q)},
$S:z+21}
A.kT6.prototype={
$0(){var x=this.a.a
B.aC(this.b,!1).aQ(x.a)
return null},
$S:0}
A.kTh.prototype={
$0(){return this.a.a.c.oR(this.b,this.c)},
$S:0}
A.kSl.prototype={
$0(){return A.kOx(this.a)},
$S:8}
A.kQO.prototype={
$1(d){return new Ai.fj(new A.kQs(this.a,this.b),null)},
$S:z+22}
A.kQs.prototype={
$2(d,e){return B.h(B.a([new F.a6(new A.kQ0(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.kQ0.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gT()
w=e.b/(x==null?C.w:x).a1(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new E.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.d)
for(q=y.F,p=0;p<3;++p){o=M.j3[p]
n=new E.e(x.a.c.b.b)
r.push(new D.rd(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=D.aWp(r,u,new A.kPw(t,q),s,y.b3)
u=new E.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.a)
for(m=y.Y,p=0;p<3;++p){o=M.j9[p]
l=new E.e(x.a.c.b.b)
n.push(new D.rd(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=D.aWp(n,u,new A.kPx(t,q),r,y.B)
r=new E.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bl[p].a)
l=x.a.c
k=y.N
m=D.mHf(j,j,l.gl0(),r,new A.kPy(t,q),m,j,t.c,k)
l=new E.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bT[p].a)
return G.bf(I.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,D.mHf(j,j,x.a.c.gkZ(),l,new A.kPz(t,q),n,j,t.d,k),j)],y.p),I.au,C.y,I.K,16,24,j)},
$S:z+5}
A.kPw.prototype={
$1(d){return this.b.$1(new A.kOT(this.a,d))},
$S:z+23}
A.kOT.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kPx.prototype={
$1(d){return this.b.$1(new A.kOS(this.a,d))},
$S:z+24}
A.kOS.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kPy.prototype={
$1(d){return this.b.$1(new A.kOR(this.a,d))},
$S:19}
A.kOR.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kPz.prototype={
$1(d){return this.b.$1(new A.kOQ(this.a,d))},
$S:19}
A.kOQ.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kQN.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.Lu(new E.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.kQt(x,d)),new B.Lu(new E.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.kQu(this.a,x,d))],y.J)},
$S:421}
A.kQt.prototype={
$0(){A.nmJ(this.a)
this.b.$0()},
$S:0}
A.kQu.prototype={
$0(){var x=this.b.a.c
new A.kQ1(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.kQ1.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.lFk.prototype={
$2(d,e){var x=null
return G.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+25}
A.lN6.prototype={
$1(d){var x,w,v,u,t=null,s=this.a,r=s==null?t:s.$1(new A.lME(d,this.c))
if(r==null)r=A4.Wl
s=B.a([this.b.$1(d)],y.p)
x=J.cH(r)
if(x.gf8(r)){w=x.gb7(r).b
s.push(D.Jz(!1,B.d(x.gb7(r).a,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,w))}for(x=x.gBJ(r),x=B.fl(x,1,t,x.$ti.l("cx.E")),w=x.$ti,x=new B.dh(x,x.gag(0),w.l("dh<cx.E>")),w=w.l("cx.E");x.B();){v=x.d
if(v==null)v=w.a(v)
u=v.b
s.push(new D.zR(new B.N(v.a,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,!1,!1,K.a1W,t))}return G.a5(B.h(s,C.k,t,C.b,C.f,24,C.c),C.n,t,C.u,t,t,t,t,t,t,!1,C.x)},
$S:z+26}
A.lME.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lN7.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.lMB(d,r.e))
if(o==null)o=A4.Wl
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=G.a5(r.c.$1(d),C.n,q,C.u,q,q,q,q,q,q,!1,C.x)
w=B.a([],y.i)
for(v=J.iO(o),u=v.gBJ(o),u=B.fl(u,1,q,u.$ti.l("cx.E")),t=u.$ti,u=new B.dh(u,u.gag(0),t.l("dh<cx.E>")),t=t.l("cx.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.B0(new B.N(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.B0(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.lMC(d),!1,!1))
if(v.gf8(o))w.push(new D.B0(B.d(v.gb7(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb7(o).b,!0,!1))
return D.bsx(w,x,p)},
$S:z+1}
A.lMB.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lMC.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.l9h.prototype={
$1(d){var x=this.a.a.c
x.w=Ae.eJ[d]
x.W()
return null},
$S:2}
A.l9i.prototype={
$0(){return new F.a6(new A.l8Z(this.a,this.b,this.c),null)},
$S:z+6}
A.l8Z.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(G.B(B.a([G.R(i,1),new B.u(280,n,A.nna(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nna(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=D.c7(m)
x=(m==null?$.c6():m).b
m=h.c
m.toString
m=D.c7(m)
if(m==null)m=$.c6()
i=h.a.c
w=i.jd(i.Q)
i=h.a.c
v=i.b.e
u=B4.vv(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gT()
t=(i==null?C.w:i).a1(1)
i=h.a.c.b.b
s=new E.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(i).gna()
q=D.n0N(n,s,n,u.b,n,new E.e(i).pI(w,v),160*C.i.H(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new E.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.e.u(m.a.w),n,n,n,n,n),B.d(new E.e(h.a.c.b.b).aZ(v),n,n,n,n,n,n,n,n,n,x.c,n,n,n,n,n),B.d(new E.e(h.a.c.b.b).pj(w,v),n,n,n,n,n,n,n,n,n,x.f,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(G.B(B.a([q,G.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.o72(h,h.a.c.Q))
i=A.l4E(h)
m.push(D.Jz(!1,B.d(new E.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),Z.ed,n,i))
m=D.Wp(B.h(m,C.k,n,C.b,C.j,12,C.c),n,n,n)
h=A.o6c(h,l)
m=l?G.B(B.a([G.R(m,2),G.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.o2E(h)
if(m==null){m=B.a([new A1.hS(A.nld(h),150,8,n),A.nkT(h)],k)
if(o!=null)m.push(o)
m.push(A.nkA(h,220))}else{i=B.aL(A.nld(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A1.hS(i,150,8,n),new A1.hS(B.a([A.nkT(h),A.nkA(h,Math.max(220,m*7/12-57))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.l3D.prototype={
$0(){return this.a.a.c.jY(-1)},
$S:0}
A.l3E.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=D.c7(p)
if(p==null)p=$.c6()
x=q.c
x.toString
x=D.c7(x)
if(x==null)x=$.c6()
w=p.b.e.u(x.a.r)
x=this.b
p=B.bc(r,r,r,r,r,r,r,r,r,w,x)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gT()
t=B6.k8(r,p,v,u==null?C.w:u)
q=q.a.c
s=new E.e(q.b.b).pn(q.Q,!0)
return B.d(t<=e.b?x:C.A.ka(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,w,C.a1,r,r,r,r)},
$S:96}
A.l3F.prototype={
$0(){return this.a.a.c.jY(1)},
$S:0}
A.l2Y.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:119}
A.l2X.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:89}
A.l9v.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:4}
A.l4L.prototype={
$0(){return A.l3T(this.a)},
$S:8}
A.l4r.prototype={
$1(d){return new A.aQE(this.a.a.c,this.b)},
$S:z+28}
A.l4p.prototype={
$1(d){return B.a([new B.Lu(new E.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.l4b(this.b,d))],y.J)},
$S:422}
A.l4b.prototype={
$0(){var x=this.a.gba()
x=x==null?null:x.a.c.oO(x.gcc())
if(x===!0)this.b.$1(!0)},
$S:0}
A.l52.prototype={
$0(){return A.l8o(this.a)},
$S:8}
A.l8S.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.bsx(B.a([new D.B0(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.l8y(d),!1,!1),new D.B0(B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.l8z(d),!0,!0)],y.i),x,v)},
$S:z+1}
A.l8y.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.l8z.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.l8a.prototype={
$1(d){return new B.n(AD.RB,d,null)},
$S:24}
A.l6e.prototype={
$1(d){var x=this.a
new A.l5Y(x,d).$0()
x.W()
return null},
$S:z+44}
A.l5Y.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.l6f.prototype={
$1(d){var x=this.a
new A.l5X(x,d).$0()
x.W()
return null},
$S:9}
A.l5X.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.l6g.prototype={
$1(d){var x=this.a
new A.l5W(x,d).$0()
x.W()
return null},
$S:z+30}
A.l5W.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.l6h.prototype={
$1(d){var x=this.a
new A.l5V(x,d).$0()
x.W()
return null},
$S:3}
A.l5V.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.l6i.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:z+31}
A.l6j.prototype={
$1(d){var x=this.a
new A.l5U(x,d).$0()
x.W()
return null},
$S:9}
A.l5U.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.l6k.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?G.B(B.a([G.R(B.h(B.a([v,u,t],s),C.k,w,C.b,C.j,24,C.c),2),G.R(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.h(B.a([v,r,u,t],s),C.k,w,C.b,C.j,24,C.c)},
$S:47}
A.iuQ.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new E.e(p),n=q.gcc(),m=n.f?n.js(o):C.dI,l=o.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),k=n.r?r:E.r4(n.a,n.b),j=B.U(2020,1,1,0,0,0,0),i=B.U(2040,12,31,0,0,0,0)
k=D.n0L($.du(),m.v(0,"start"),j,r,l,i,n.gpQ(),k)
i=o.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
l=n.c
j=C.q.cs(l,60)
l=C.q.a6(l,60)
x=m.v(0,"end")
w=o.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=n.d
v=B.a([],y.Z)
for(u=y.R,t=0;t<3;++t){s=H.bl[t]
v.push(new D.rd(s.a,new B.N(E.aX(s.b,p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),u))}p=D.aWp(v,w,new A.iuv(q),n,y.N)
n=o.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
w=o.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([k,new A.crA(new N.eD(j,l,0),new A.iuw(q),i,x,r),p,D.mHp(r,m.v(0,"note"),w,n,5,2,new A.iux(q))],y.p),C.k,r,C.b,C.f,16,C.c)},
$S:85}
A.iuw.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gcc()
new A.iu2(x,d).$0()
w.W()}},
$S:z+32}
A.iu2.prototype={
$0(){var x=this.b
return this.a.gcc().c=x.a*60+x.b},
$S:0}
A.iuv.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iu3(x,d).$0()
w.W()
return null},
$S:1}
A.iu3.prototype={
$0(){return this.a.gcc().d=this.b},
$S:0}
A.iux.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iu1(x,d).$0()
w.W()
return null},
$S:1}
A.iu1.prototype={
$0(){return this.a.gcc().e=this.b},
$S:0}
A.lp4.prototype={
$0(){return new F.a6(new A.lo7(this.a),null)},
$S:z+6}
A.lo7.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3=null,b4=B.S(b5,C.z)
b4=b4==null?b3:b4.gT()
x=(b4==null?C.w:b4).a1(1)
w=b6.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c\xa0":"\xa0\xb7\xa0"
b4=this.a
t=b4.a.c.gnR()
s=new E.e(b4.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(D.xY(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.o8l(b4,t[o]))
p=b4.a.c.b.b
m=B.d(new E.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3)
p=n===0?b3:new E.e(p).oa(new B.aV(t,new A.lnu(),B.aM(t).l("aV<1>")).gag(0),t.length)
p=p==null?b3:B.d(p,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3)
q.push(D.xY(b3,!1,b3,AZ.SV,new A.lnv(b4),!1,b3,b3,b3,p,m,b3,b3,b3))
l=new A.UF(s,q,AY.iT)
k=b4.a.c.god()
q=new E.e(b4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(D.xY(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=F.a_(k,0,y._),n=J.P(p.a),p=p.b,m=new F.a0(n,p),j=y.w,i=y.ch,h=y.O;m.B();){g=m.c
g=g>=0?new B.v(p+g,n.gF()):B.M(B.X())
f=g.a
e=g.b
g=b4.c.q(i)
g=g==null?b3:g.w.c
if(g==null)g=$.c6()
d=b4.c.q(i)
d=d==null?b3:d.w.c
if(d==null)d=$.c6()
d=d.a.dx.v(0,L.TL[C.q.a6(f,5)])
d.toString
d=D.eF(g.a,d,7)
g=b4.a.c.b.b
a0=e.a
a1=E.aX(a0[3],g)
g=new E.e(g).nQ(e)
a2=b4.c
a2.toString
a2=B.a2(a2,C.z,j)
a2=a2==null?b3:a2.w
a2=a2==null?b3:a2.gT()
if((a2==null?C.w:a2).a1(1)>=1.5)a2="\n"
else a2=b4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new D.Fi(new B.N(a1,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(g+a2+b4.a.c.ca(a0[4]),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.u(14,14,new D.ft(d,b3,C.C,b3),new F.aw("today-blocks-lead-"+f,h)),b3,b3,b3,!1,b3,b3,b3,!1,b3,b3,b3))}s.push(D.xY(b3,!1,b3,Aq.qS,new A.lnw(b4),!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
a3=new A.UF(q,s,A3.o9)
a4=b4.a.c.gmX()
s=new E.e(b4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a4.length===0)q.push(D.xY(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=a4.length,o=0;o<a4.length;a4.length===p||(0,B.H)(a4),++o){a5=a4[o]
n=b4.a.c.b.b
m=E.aX(a5.b,n)
n=new E.e(n).gct()[B.b7(a5.f)-1]
i=b4.c
i.toString
i=B.a2(i,C.z,j)
i=i==null?b3:i.w
i=i==null?b3:i.gT()
if((i==null?C.w:i).a1(1)>=1.5)i="\n"
else i=b4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new D.Fi(new B.N(m,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(n+i+b4.a.c.ca(a5.d),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.c1(B_.pT,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,new F.aw("today-later-lead-"+a5.a,h)),b3,b3,new A.lnx(b4,a5),!1,b3,b3,b3,!1,b3,b3,b3))}a6=new A.UF(s,q,A3.oa)
s=new E.e(b4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(p=F.a_(H.bT,0,y.P),n=J.P(p.a),p=p.b,m=new F.a0(n,p);m.B();){j=m.c
j=j>=0?new B.v(p+j,n.gF()):B.M(B.X())
a7=j.b
i=a7.a
g=b4.a.c
d=g.b.b
a0=a7.b
a1=E.aX(a0,d)
j=L.TL[C.q.a6(j.a,5)]
d=E.aX(a0,d)
a8=g.jq(i)
A:{if(a8!=null){g=b4.a.c.b.b
g=E.aX(a8.b,g)
break A}g=new E.e(b4.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new D.Fi(new B.N(d,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(g,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.a4(!0,new D.Jy(a1,b3,36,j,b3,new F.aw("today-team-lead-"+i,h)),b3),b3,b3,b3,!1,b3,b3,b3,!1,b3,b3,b3))}a9=new A.UF(s,q,A3.n5)
s=b4.a.c.jF(H.iX)
b0=P.lr(new A.lnz(b4,u),b4.a.c.a.e.$0(),s,y.k)
s=new A.lor()
b1=new F.co(A.o8R(b4),b4.w)
b2=new F.co(A.o9a(b4),b4.y)
q=b4.a.c.b.b
p=$.du()
n=new E.e(q).gct()[B.b7(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new E.e(q).hK(p)
q=b4.c
q.toString
q=D.c7(q)
if(q==null)q=$.c6()
j=b4.c
j.toString
j=D.c7(j)
if(j==null)j=$.c6()
j=B.d(n+m+p,b3,b3,b3,b3,b3,b3,b3,b3,b3,q.b.e.u(j.a.Q),b3,b3,b3,b3,b3)
q=new E.e(b4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
p=b4.c
p.toString
p=D.c7(p)
if(p==null)p=$.c6()
n=b4.c
n.toString
n=D.c7(n)
if(n==null)n=$.c6()
n=B.a([B.h(B.a([j,B.J(b3,b3,b3,B.d(q,b3,b3,b3,b3,b3,b3,b3,b3,b3,p.b.b.u(n.a.r),b3,b3,b3,b3,b3),!1,b3,b3,b3,b3,b3,!1,b3,!1,b3,b3,!0,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,C.o,b3)],r),C.v,b3,C.b,C.j,4,C.c)],r)
if(v)C.d.D(n,B.a([T.lN(b3,B.a([new T.fn(b3,b3,B.a([b1,C.an,b2],r))],y.S),A2.nR,Q.dB,Q.fG),A.o88(b4,l,a9,t.length!==0),G.B(B.a([G.R(s.$1(B.a([a3,a6],r)),1),G.R(b0,1)],r),C.v,b3,C.b,C.j,24,b3,b3)],r))
else C.d.D(n,B.a([b1,b2,B.jp(l,b4.x,b3,b3),a3,a9,b0,a6],r))
return s.$1(n)},
$S:10}
A.lnu.prototype={
$1(d){return d.y},
$S:z+2}
A.lnv.prototype={
$0(){return this.a.bA(H.dd)},
$S:0}
A.lnw.prototype={
$0(){return this.a.bA(H.fm)},
$S:0}
A.lnx.prototype={
$0(){return this.a.dz(this.b)},
$S:0}
A.lnz.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new E.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fd(j.a.c.z.a[0]))h.push(D.xY(k,!1,k,k,k,!1,k,k,k,k,B.d(new E.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=F.a_(j.a.c.z.a[0],0,y.n),w=J.P(x.a),x=x.b,v=new F.a0(w,x),u=y.O,t=this.b,s=e.b;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.X())
q=r.b
p=q.a
switch(p[1].a){case 0:o=U.cU
break
case 1:o=AT.lt
break
case 2:o=Ar.yW
break
case 3:o=Bb.kc
break
default:o=k}n=j.a.c
n=new E.e(n.b.b).lf(q,n.d0(p[3]))
m=j.a.c.b.b
l=E.aX(p[4],m)
p=p[0]
s.toString
p=new E.e(m).ph(p,s)
h.push(new D.Fi(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(l+t+B.kn(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c1(o,k,k,k,k,k,k,k,k,k,k,k,k,new F.aw("today-feed-lead-"+r.a,u)),k,k,k,!1,k,k,k,!1,k,k,k))}return new A.UF(i,h,Bh.qj)},
$S:z+33}
A.lor.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lgs.prototype={
$3$level(d,e,f){var x=f?Q.fG:Q.mj
return T.lN(null,B.a([new T.fn(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nR,Q.dB,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:176}
A.lip.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.liM.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:r=v.b
q=r.a
p=v.a?new E.e(q.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new E.e(q.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
q=v.c
u=C.i.H(q,1,1.6)
t=r.c
t.toString
x=2
return B.ae(D.cl5(new A.ljm(p,r,48*u,q,v.d,v.e,v.f),t,y.N),$async$$0)
case 2:s=e
if(r.c!=null&&s!=null){r=r.a.c
q=r.a
q.oe(s)
r.z=q.giY()
r.W()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.ljm.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.B0(B.d(new E.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.liY(d),!1,!1)],y.i),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.b8)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Ab.bW(E.aX(t.b,s.b.b),q,q,q,q,B.a([s.ca(t.d)],v),q,!0,t.a))}x=r.r
return D.bsx(m,Ab.qP(!0,j,q,new A.liZ(n,r.f,x),new A.lj_(n),q,q,new A.lj0(l,n),new A.lj1(x,n),l*k,q,new A.lj3(d),q,p),o)},
$S:z+1}
A.liY.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lj3.prototype={
$1(d){var x=B.fL(d.x)
B.aC(this.a,!1).aQ(x)
return null},
$S:z+34}
A.lj_.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bt_(e.a,!0,x,x,e.b,x,x,x,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,x,new A.liP(e),Am.jI,!1,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,I.bg,x)},
$S:z+35}
A.liP.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.liZ.prototype={
$1(d){var x=null
return new B.n(AO.aW,B.d(new E.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f.u(this.c.w),x,x,x,x,x),x)},
$S:27}
A.lj0.prototype={
$3(d,e,f){return new B.t(new B.E(0,1/0,this.a,1/0),new A.dcX(e.a,f.k(0,C.t),f.k(0,C.B),this.b.a.c.b.b===H.ao,null),null)},
$S:z+36}
A.lj1.prototype={
$3(d,e,f){var x=null,w=this.b.c
w.toString
w=D.c7(w)
if(w==null)w=$.c6()
return B.h(B.a([e,new G.at(1,C.T,new D.ft(D.ke(this.a,x,w.d.a.d),new B.n(B0.b1,f,x),C.C,x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:129}
A.lhS.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.e3(s.a)
x=new E.e(t).or(s)
u=new E.e(u.a.c.b.b).p6(x)
t=w.e
t=w.d?t.Q:t.w
return new B.i5(B.J(v,v,v,Ac.cL(C.F,B.d(x,M.ju,v,v,v,v,v,v,v,v,w.c.a.wZ(t,Y.a4,44,1.1),v,C.U,v,v,v),Ad.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.liq.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.aX(x.c.b,v)}else v=new E.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jt,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:348}
A.lir.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lit.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=D.Jz(!1,B.d(new E.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Av.Fz,Ah.hN,s.goE())
s=u.b.length===0
x=s?t:u.c
w=D.kG(B.d(new E.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.Fv,!1,Ah.i0,x)
if(u.d)v=Af.tH(q,t,t,8,w,12)
else{s=s?t:u.c
v=D.Jz(!1,B.d(new E.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.Fu,t,s)}s=e.d<1/0?C.a8:C.T
return B.h(B.a([new G.at(1,s,u.e,t),v],y.p),C.k,t,C.cQ,C.f,16,C.c)},
$S:16}
A.lla.prototype={
$4(d,e,f,g){var x,w,v=null,u=this.a,t=u.dx,s=t.v(0,g)
s.toString
x=this.b.c
x.toString
x=D.c7(x)
s=D.eF(u,s,(x==null?$.c6():x).d.a.e)
x=this.c
w=t.v(0,g)
w.toString
w=B.d(e,v,v,v,v,v,v,v,v,v,x.r.u(u.j8(w)),v,v,v,v,v)
t=t.v(0,g)
t.toString
return new D.ft(s,new B.n(Ag.eT,B.J(v,v,v,B.h(B.a([w,Ac.cL(C.F,B.d(f,v,v,v,v,v,v,v,v,v,x.c.cF(u.j8(t),Y.a4),v,v,v,v,v),Ad.aB)],y.p),C.k,v,C.cQ,C.j,4,C.c),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,e+", "+f,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v),C.C,new F.aw("today-stat-"+d,y.O))},
$S:z+37}
A.lkX.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.S(d,C.z)
p=p==null?q:p.gT()
p=(p==null?C.w:p).a1(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).dI(w.gj9().length)
u=new E.e(x.a.c.b.b).aZ(r.b)
w=x.a.c.b.b
t=new A.ddJ(new E.e(w),r.c,e.b/p<260,q)
p=r.d
s=y.p
s=B.a([T.lN(q,B.a([new T.fn(q,q,B.a([p.$4("tasks",new E.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,K.w2),C.an,p.$4("hours",new E.e(x.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,K.yd)],s))],y.S),L.dYj,Q.dB,Q.fG)],s)
if(e.d<1/0)s.push(G.R(t,1))
else{p=B.S(d,C.z)
p=p==null?q:p.gT()
s.push(new B.u(q,132*C.i.H((p==null?C.w:p).a1(1),1,1.5),t,q))}return B.h(s,C.k,q,C.b,C.j,16,C.c)},
$S:16}
A.lgN.prototype={
$0(){var x=this.b
return this.a.a.c.iU(B.a([x.a],y.s),!x.y)},
$S:0}
A.i_M.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ig2.prototype={
$2(d,e){var x,w=null,v=this.b,u=D.ke(v,w,8),t=this.a,s=t.c
if(s<=0)v=Bf.ez
else{x=e.d
x=C.i.H(x*s,16,x)
v=D.eF(v,this.c,8)
v=new B.u(16,x,new D.ft(v.HY(t.d?w:0),w,C.C,w),w)}return new D.ft(u,new B.a7(AE.bh,w,w,v,w),C.C,w)},
$S:z+38}
A.lBl.prototype={
$1(d){return new D.a1v(d,null)},
$S:z+40}
A.lB4.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new E.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.bsx(B.a([new D.B0(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lAJ(d),!1,!1),new D.B0(B.d(new E.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lAK(d),!1,!0),new D.B0(B.d(new E.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lAL(d),!0,!1)],y.i),u,v)},
$S:z+1}
A.lAJ.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lAK.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.lAL.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.lC0.prototype={
$0(){return this.a.bA(this.b)},
$S:0}
A.lzK.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="maya",g="Fieldwork Studio",f=this.a,e=f.a.c
if(!e.f){x=B.b2(A8.azp,i,i,i,i,i,i,i,i,i,i,i,i,i)
e=e.b.b
w=B.d(new E.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.aj0(D.Wp(D.aj5(B.a([D.Jz(!1,B.d(new E.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,new A.lzq(f))],y.p),x,i,K.bou,w),i,i,i),i,!1,!0,i)}v=B.a2(d,C.ab,y.w).w.a.a>=1024
e=B.a([],y.z)
for(x=F.a_(B.a([new B.v(f.w,O.aF),new B.v(f.x,O.br),new B.v(f.y,O.br),new B.v(f.z,O.aF)],y.aP),0,y.b),w=J.P(x.a),x=x.b,u=new F.a0(w,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,w.gF()):B.M(B.X())
s=t.a
r=t.b
t=f.a.c.b.b
e.push(new D.a1w(r.a,new E.e(t).gkn()[s].a,new E.e(t).gkn()[s].b,r.b))}x=f.a.c
w=x.CW
u=B.a([],y.m)
for(q=0;q<4;++q){t=H.bK[q].a
p=A5.r8[t]
o=new E.e(f.a.c.b.b)
u.push(new D.Wt(new B.c1(p,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.N([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),o.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}t=f.a.c
p=t.r
o=t.as
if(v)n=new F.a6(new A.lzr(f),i)
else{n=new E.e(t.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
n=new D.Ww(A.l4E(f),Z.ed,n,i,i,K.b2Q,i)}t=t.d0(h)
m=B.d(f.a.c.d0(h),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=f.a.c
k=l.b.b
j=B.d(new E.e(k).j(g,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",g),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
m=D.Wu(B.a([D.xY(i,!1,i,new D.Jy(t,i,36,i,i,i),new A.lzs(f),!1,new E.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.d0(h),!1,i,j,m,i,i,i)],y.p),i,i)
switch(f.a.c.r.a){case 0:t=A.o9u(f)
break
case 1:t=A.o5Q(f)
break
case 2:t=A.o6M(f)
break
case 3:t=A.o6z(f)
break
default:t=i}return D.n14(new D.bsM(t,u,p.a,new A.lzt(f),i,!1,new A.e3b(v,i),n,m,o==null,i),x.gpS(),w,e)},
$S:142}
A.lzq.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fg(H.bk)
return null},
$S:0}
A.lzt.prototype={
$1(d){return this.a.bA(H.bK[d])},
$S:2}
A.lzr.prototype={
$2(d,e){var x,w,v,u=null,t="Add entry",s="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",r="Eintrag hinzuf\xfcgen",q=D.c7(d)
if(q==null)q=$.c6()
x=q.c.V(C.oi).gdc()
w=this.a
x=At.Do(d,new E.e(w.a.c.b.b).j(t,s,"\u8a18\u9332\u3092\u8ffd\u52a0",r),q.b.e.zu(D.pK(C.am),C.am))+20+8<=e.b-x?Z.ed:u
v=A.l4E(w)
return D.Jz(!1,B.d(new E.e(w.a.c.b.b).j(t,s,"\u8a18\u9332\u3092\u8ffd\u52a0",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x,u,v)},
$S:z+41}
A.lzs.prototype={
$0(){return this.a.bA(H.pe)},
$S:0}
A.krx.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfG().b,u=new A.kry(w),t=new A.krz(v),s=t.$1(C.ad),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ad
break
case 2:q=C.I
break}return D.n0D(q,new A.kru(w,v),r,!1,x,new B.lI(v.b.b,x,x),x,new A.krv(u),new A.krw(u),M.ib,s,"Stint")},
$S:z+42}
A.kry.prototype={
$1(d){var x=this.a
return new A.cfq(x.gfG(),x.e)},
$S:7}
A.krz.prototype={
$1(d){var x=this.a,w=D.nCh(x.r,x.f,d)
if(x.c)return w.lB(Bl.hK)
return w},
$S:z+43}
A.krv.prototype={
$1(d){return B.a([A.mSY(this.a)],y.ci)},
$S:149}
A.krw.prototype={
$1(d){return A.mSY(this.a)},
$S:97}
A.kru.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c4(q)
q=r.oX(!0,q)
r=this.a
x=B.ay(y.c7,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cF(C.cX,!u,!1,!1,u,C.aO),new A.krs(r))}return new P.ho(s,B.hm(Bk.Ed(new AU.hv(x,e,t),new A.krt(r)),q),t)},
$S:z+29}
A.krt.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.ic()},
$S:0}
A.krs.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.hz()},
$S:0}
A.lNK.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:130};(function installTearOffs(){var x=a._instance_0u
x(A.bUY.prototype,"git","cf",4)
var w
x(w=A.bmW.prototype,"gij","hz",3)
x(w,"gis","eo",4)
x(w,"glc","ic",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.j,[A.cr5,A.crA,A.cqZ,A.de_,A.bkA,A.UF,A.ddJ,A.djj,A.dcX,A.e3b])
x(B.da,[A.eHX,A.eHU,A.ing,A.inh,A.ipa,A.ipb,A.ipc,A.inM,A.inN,A.ipd,A.ipe,A.ipg,A.ipi,A.ipk,A.ipl,A.i1n,A.i1b,A.i0X,A.i0Y,A.jWa,A.kYZ,A.kYY,A.kYy,A.kXG,A.kXF,A.kXD,A.kXE,A.kU_,A.kWn,A.kUY,A.kWo,A.kWq,A.kUW,A.kWr,A.kUV,A.kWs,A.kUU,A.kNx,A.kMx,A.kMz,A.kNX,A.kTg,A.kQO,A.kPw,A.kPx,A.kPy,A.kPz,A.kQN,A.kQ1,A.lN6,A.lME,A.lN7,A.lMB,A.l9h,A.l2Y,A.l2X,A.l9v,A.l4r,A.l4p,A.l8S,A.l8a,A.l6e,A.l6f,A.l6g,A.l6h,A.l6j,A.iuw,A.iuv,A.iux,A.lnu,A.lor,A.lgs,A.lip,A.ljm,A.lj3,A.liP,A.liZ,A.lj0,A.lj1,A.lhS,A.liq,A.lla,A.lBl,A.lB4,A.lzt,A.kry,A.krz,A.krv,A.krw,A.lNK])
x(B.dW,[A.eHV,A.eHW,A.eFm,A.imJ,A.imL,A.is_,A.irE,A.ipn,A.ipm,A.i1c,A.kYk,A.kY6,A.kXC,A.kWW,A.kWu,A.kUS,A.kQs,A.kQ0,A.lFk,A.l8Z,A.l3E,A.l6i,A.l6k,A.iuQ,A.lo7,A.lnz,A.lj_,A.lir,A.lit,A.lkX,A.i_M,A.ig2,A.lzK,A.lzr,A.krx,A.kru])
x(B.k,[A.bUH,A.aQE,A.bM4,A.cfq])
x(B.l,[A.bUY,A.bVp,A.bmW,A.e3_])
x(B.dS,[A.iph,A.ipj,A.i1i,A.i1a,A.i0F,A.i0D,A.i0E,A.kSD,A.kUX,A.kWt,A.kNy,A.kNz,A.kNb,A.kNA,A.kMA,A.kM8,A.kMB,A.kMC,A.kTM,A.kTB,A.kT6,A.kTh,A.kSl,A.kOT,A.kOS,A.kOR,A.kOQ,A.kQt,A.kQu,A.lMC,A.l9i,A.l3D,A.l3F,A.l4L,A.l4b,A.l52,A.l8y,A.l8z,A.l5Y,A.l5X,A.l5W,A.l5V,A.l5U,A.iu2,A.iu3,A.iu1,A.lp4,A.lnv,A.lnw,A.lnx,A.liM,A.liY,A.lgN,A.lAJ,A.lAK,A.lAL,A.lC0,A.lzq,A.lzs,A.krt,A.krs])
w(A.d2C,B.nI)})()
B.ct(b.typeUniverse,JSON.parse('{"cr5":{"j":[],"b":[]},"crA":{"j":[],"b":[]},"cqZ":{"j":[],"b":[]},"bUH":{"k":[],"b":[]},"bkA":{"j":[],"b":[]},"aQE":{"k":[],"b":[]},"bVp":{"l":["aQE"]},"UF":{"j":[],"b":[]},"bmW":{"l":["cfq"]},"bM4":{"k":[],"b":[]},"cfq":{"k":[],"b":[]},"bUY":{"l":["bUH"]},"de_":{"j":[],"b":[]},"d2C":{"Z":[]},"ddJ":{"j":[],"b":[]},"djj":{"j":[],"b":[]},"dcX":{"j":[],"b":[]},"e3b":{"j":[],"b":[]},"e3_":{"l":["bM4"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eQ"),D:x("Dz<ep>"),x:x("Dz<y>"),j:x("rd<eQ>"),E:x("rd<eg>"),R:x("rd<m>"),Y:x("rd<em>"),F:x("rd<en>"),A:x("rd<r>"),k:x("aW"),I:x("e5"),U:x("o<JA>"),u:x("o<Mj>"),m:x("o<Wt>"),i:x("o<B0>"),V:x("o<zS>"),T:x("o<Dz<ep>>"),f:x("o<Dz<y>>"),G:x("o<rd<eQ>>"),Q:x("o<rd<eg>>"),Z:x("o<rd<m>>"),a:x("o<rd<em>>"),d:x("o<rd<en>>"),K:x("o<rd<r>>"),g:x("o<Qf>"),o:x("o<Mm>"),z:x("o<a1w>"),bT:x("o<f>"),am:x("o<fC>"),e:x("o<cO>"),c:x("o<di>"),b8:x("o<bW>"),aP:x("o<+(dO<l<k>>,jv)>"),J:x("o<+label,run(m,~())>"),ci:x("o<d6<@>>"),s:x("o<m>"),S:x("o<fn>"),p:x("o<b>"),L:x("o<b9?>"),r:x("ak<fk>"),cl:x("ak<l<k>>"),c1:x("ak<bVp>"),t:x("ak<bmW>"),w:x("eS"),W:x("ep"),aX:x("eD"),b:x("+(dO<l<k>>,jv)"),P:x("+id,name(m,+(m,m,m,m))"),n:x("+at,kind,minutes,person,subject(aW,p6,x,m,+(m,m,m,m))"),_:x("+date,end,id,note,project,start(aW,x,m,+(m,m,m,m),m,x)"),c7:x("fY"),aa:x("eg"),N:x("m"),B:x("em"),b3:x("en"),v:x("lO<m>"),O:x("aw<m>"),cb:x("aw<m?>"),l:x("b"),C:x("V"),cE:x("aH<f?>"),aY:x("aH<aD?>"),ch:x("aR2"),y:x("y"),bk:x("r"),q:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
L.bnR=new D.Qa(64,20,null)
L.TL=x([K.AV,K.w2,K.yd,K.AW,K.w3],B.L("o<vL>"))
L.cqn=new AW.y2(12)
L.dYj=new B.cj([1,L.cqn],B.L("cj<x,pj>"))
L.bok=new D.aj3(null,24,null)
L.ecO=new B.n(A6.JW,L.bok,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"oL2","nHt",()=>{var w,v,u,t,s=B.a([],B.L("o<oD>"))
for(w=$.mYE(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.wy(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["BB9Ow9J4sKRWvJCTcDCIWIokgJk="]=a.current})($__dart_deferred_initializers__);