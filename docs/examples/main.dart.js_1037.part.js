((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,Aq,Ar,As,At,A={clH:function clH(d,e,f){this.c=d
this.d=e
this.a=f},cmb:function cmb(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.x=g
_.a=h},eyS:function eyS(d){this.a=d},eyP:function eyP(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},eyQ:function eyQ(d,e,f){this.a=d
this.b=e
this.c=f},eyR:function eyR(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},clA:function clA(d,e){this.f=d
this.a=e},ewh:function ewh(){},
mWu(d){var x,w,v,u,t,s=null,r=S.x5(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).b4(q)
w=new E.e(d.a.c.b.b).mu(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).b4(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=O.e8
break A}t=O.f2
break A}r=A.miL(u,v?s:new E.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).b4(o)
u=new E.e(d.a.c.b.b).mu(o)
return B.a([r,A.miL(s,s,new E.e(d.a.c.b.b).ql(n),w,s,x,u)],y.g)},
nDd(d){var x,w,v,u=null,t=d.a.c.glI().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pF(x.gpX(),t)
x=A.miL(u,u,new E.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
mWa(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=S.x3(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).gkP()
s=S.x4(s)
return B.i(B.a([D.aTg(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),D.VA(new D.boA(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
mVS(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glI().length,n=d.a,m=d.c
if(o===0){o=new E.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=D.c4(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c3():m).b.f,w,w,w,w,w))}else{o=new E.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=D.c4(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c3():m).b.f,w,w,w,w,w)
n=d.a.c
m=new E.e(n.b.b).j(v,u,t,s)
n=S.x1(n)
x=d.a.c
C.d.D(p,B.a([o,new D.boP(n,m,new A.jF3(d),new E.e(x.b.b).gkP(),S.x2(x),e,w)],q))}p=B.i(p,C.k,w,C.b,C.j,12,C.c)
return B.i(B.a([D.aTg(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),D.VA(p,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
nGg(d){var x=null
return B3.ww(B.J(x,x,x,B.uf(C.n,x,d.f,C.e4,B.vh(),new A.kEM(d),x,x,C.jm,!1,x,C.jA),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kEO(d),y.H)},
nFW(d){return new A.kyY(d)},
mXX(d){var x
d.e.fX(I.dt)
x=d.a.c
new A.kAe().$1(x.c)
x.X()},
nGc(d){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gjD(),j=J.hh(d.a.c.z.a[3])&&l.go6()
m=d.a.c
x=m.b.b
w=B.d(new E.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=y.p
u=D.aTn(B.a([D.EE(Al.uC,n,m.gea(),n,new E.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.gj2()],v),n,w)
w=d.a.c.b.b
w=B.a([D.mCL(d.e,new E.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.kCo(d),new E.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aH(new A.kCp(d,l),n)],v)
if(l.gj8()>0){m=B.a([],v)
x=l.a
if(x!==M.fu)m.push(D.mCv(B.d(new E.e(d.a.c.b.b).uv(x),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.kCq(d),!0))
for(x=l.d,x=x.gaR(x);x.B();){t=x.gF()
m.push(new D.ahh(new B.O(d.a.c.ci(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.kCr(d,t),n))}for(x=l.e,x=x.gaR(x);x.B();){t=x.gF()
m.push(new D.ahh(new B.O(d.a.c.d6(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.kCs(d,t),n))}w.push(Ak.i2(m,I.au,8,8))}if(d.a.c.e)w.push(A.nEZ(d))
m=B.b2(j?Az.yu:V.EW,n,n,n,n,n,n,n,n,n,n,n,n,n)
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
if(j){s=A.nFW(d)
v.push(D.kr(B.d(new E.e(d.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,s))}q=D.VA(D.ahr(v,m,x,K.DC,t),n,n,n)
m=d.a.c
if(m.y!==M.ex){x=B.aM(w,y.l)
x.push(d.kA(new A.kCt(q)))
return D.miJ(A.ahm(B.i(x,C.k,n,C.b,C.j,16,C.c),n,!1,!0,u),m.gea())}m=d.c
m.toString
p=B.a4(m,n,y.w).w
m=p.a.a
if(m>=1024)o=32
else o=m>=600?24:16
m=d.a.c
return D.miJ(A.ahm(new F.a6(new A.kCu(o,p,w,k,q,d),n),n,!0,!1,u),m.gea())},
nEZ(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.mXz(d,W.fR(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.eyw(B.d(new E.e(m.b.b).oS(W.fR(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.DD),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=G.bg(I.L,B.a([m,D.EE(Ap.uB,p,x.goR(),p,new E.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.aA,C.x,I.L,8,8,p)
m=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.U)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mG(o)
q.D(0,r.d)
r=new W.lP(q,u).gag(0)===0?p:s.b
v.push(new D.J1(s.a,r,s.c,p))}return G.bg(I.f3,B.a([x,D.miC(!0,v,m)],w),I.aA,C.x,I.L,8,8,p)},
nF9(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.ct([r],q),o=d.a.c
if(o.e)x=W.fR(o.d,q).a.k(0,r)
else{q=o.as
x=(q==null?s:q.b.a)===r}q=d.a.c
q=q.e?new B.a2(!0,new D.VB(x,C.l,!1,s,s),s):new B.a2(!0,new D.J_(q.d6(e.e),s,36,L.SK[C.q.a5(C.d.eN(H.bX,new A.kui(e)),5)],s,s),s)
o=d.a.c
w=B.d(E.b_(e.b,o.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=o.ci(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(o+u+new E.e(v).hP(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=d.a.c
u=o.e?x:s
t=D.xw(u,!1,s,q,new A.kuj(d,e),x,s,!1,s,v,w,s,s,s)
q=o.b.b
q=B.a([new D.LF(B.d(e.y?new E.e(q).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new E.e(q).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),new A.kuk(d,p,e),B.b2(U.cM,s,s,s,s,s,s,s,s,s,s,s,s,s),!1),new D.LF(B.d(new E.e(q).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),new A.kul(d,p),B.b2(Aj.n6,s,s,s,s,s,s,s,s,s,s,s,s,s),!0)],y.o)
q=B.a([G.Q(D.mCP(B.J(s,s,s,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,x,s,s,s,s,s,s,s,s,C.o,s),q),1)],y.p)
if(!d.a.c.e)q.push(new B.n(As.o5,A.nFk(d,p,r),s))
return G.C(q,C.h,s,C.b,C.j,0,s,s)},
mXz(d,e){var x,w,v,u,t=null,s=e.gfa(e)&&J.nk(d.a.c.z.a[3],new A.ktn(e)).cI(0,new A.ktp()),r=d.a
if(s){x=r.c
w=new E.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new E.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b2(s?Ax.JP:U.cM,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new D.zq(x,new A.ktq(d,e,s),u,!1),new D.zq(B.d(new E.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.ktr(d,e),B.b2(Bd.uy,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new D.zq(B.d(new E.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.kts(d,e),B.b2(Aj.n6,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.V)},
nFk(d,e,f){var x=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.mCF(!0,new A.kuI(d,f),A.mXz(d,e),x)},
bhC(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$bhC=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cR(),$async$bhC)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$bhC,w)},
mXN(d,e){return A.bhC(d,e,new A.kA1(d,e))},
e_L(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e_L=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mtE(null,new A.kzy(d),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e_L)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bhC(d,e,new A.kzz(d,e,u)),$async$e_L)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e_L,w)},
kvb(d){return A.nFt(d)},
nFt(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kvb=B.ar(function(e,f){if(e===1)return B.an(f,w)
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
return B.ae(A.mtE(new A.kx9(u,d),new A.kxa(u,d),new E.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new E.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kvb)
case 2:return B.ao(null,w)}})
return B.ap($async$kvb,w)},
nFI(d){return new A.kyH(d)},
nLQ(d){return new F.a6(new A.lji(d),null)},
mtE(d,e,f,g,h,i){if(B.a4(g,C.af,y.w).w.a.a<600)return D.mwL(new A.lqQ(d,e,i),g,null,h,i)
return D.cfG(new A.lqR(d,h,e,f,i),g,i)},
nHh(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=Ae.eS[x]
v=new E.e(d.a.c.b.b)
q.push(new B.O([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.miN(new A.kPm(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.aTn(B.a([d.gj2()],r),t,q)
r=d.c
r.toString
r=B.a4(r,C.af,y.w).w
return A.ahm(A.mrv(d,d.kA(new A.kPn(u,d,s))),t,r.a.a>=1024,!0,q)},
mYl(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qN(w.Q)
w=d.a.c.b.b
return G.C(B.a([D.EE(AB.F0,x,new A.kK8(d),x,new E.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),G.Q(B.J(x,x,x,new B.a2(!0,new F.a6(new A.kK9(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.EE(AC.RS,x,new A.kKa(d),x,new E.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
nGL(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
a4.toString
a4=D.c4(a4)
if(a4==null)a4=$.c3()
x=a5.a.c
w=x.Q
v=x.n2(w)
x=a5.c
x.toString
x=B.U(x,C.A)
x=x==null?a3:x.gT()
u=(x==null?C.w:x).a7(1)>=1.6
if(v.length===0)return D.VA(D.ahr(C.aE,AH.rW,a3,K.DC,B.d(new E.e(a5.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)),a3,a3,a3)
x=a5.a.c.pQ(w,a6)
t=y.p
s=B.a([],t)
for(r=a5.a.c.nE(w),q=r.length,p=y.am,a4=a4.a.w,o=0;o<r.length;r.length===q||(0,B.H)(r),++o){n=r[o]
m=new E.e(a5.a.c.b.b).oc(n)
if(u)l="\n"
else l=a5.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).b4(k.hD(w)[B.b8(n)-1])
l=B.a([new B.bQ(l+k,a3,a3,C.a2,a3,a3,a3,a3,a3,a3,new B.aC(!0,a4,a3,a3,a3,a3,a3,C.aF,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],t)
for(j=C.d.gaR(v),i=new B.ma(j,new A.kJv(n));i.B();){h=j.gF()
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
k.push(new D.EF(new B.O(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.O(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,f,a3,a3,!1,a3,a3,a3,!1,a3,a3,a3))}s.push(new D.a0l(new B.O(a3,new B.bQ(m,l,a3,C.a2,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.i(k,C.k,a3,C.b,C.j,0,C.c),a3,a3,n,a3))}return D.mCq(s,x,Bg.dL,!0,new A.kJx(a5,w),y.k)},
nHo(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kx(7,f)
for(x=0;x<7;++x)e[x]=B.T(B.am(a0),B.aw(a0),B.aF(a0)+x,0,0,0,0)
w=d.a.c.hD(a0)
v=y.s
u=B.a([],v)
for(f=F.a0(e,0,f),t=J.P(f.a),f=f.b,s=new F.a1(t,f);s.B();){r=s.c
r=r>=0?new B.w(f+r,t.gF()):B.M(B.X())
q=d.a.c.b.b
u.push(new E.e(q).gcw()[B.b8(r.b)-1]+" "+new E.e(q).b4(w[r.a]))}f=d.c
f.toString
f=B.U(f,C.A)
f=f==null?k:f.gT()
f=(f==null?C.w:f).a7(12)
t=d.a.c.b.b
s=new E.e(t).j(j,i,h,g)
t=C.d.aF(u,new E.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.cq[B.b8(o)-1]:new E.e(u).gcw()[B.b8(o)-1])}u=new E.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=F.a0(w,0,y.q),n=J.P(q.a),q=q.b,m=new F.a1(n,q);m.B();){l=m.c
l=l>=0?new B.w(q+l,n.gF()):B.M(B.X())
r.push(new N.cR(l.a,l.b/60))}u=B.a([new N.dr(u,r)],y.c)
r=new E.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a2(!0,D.mCs(v,new A.kPz(d),180*C.i.H(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
kKw(d){var x=0,w=B.aq(y.H),v,u,t
var $async$kKw=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mtE(new A.kKR(d,u),new A.kKS(d,u),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$kKw)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.mbk(t,new E.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ao(null,w)}})
return B.ap($async$kKw,w)},
kL7(d){return new A.kLj(d)},
nGT(d){return new A.kLr(d)},
kOz(d){var x=0,w=B.aq(y.H),v
var $async$kOz=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(D.cfG(new A.kP_(d),v,y.y),$async$kOz)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fm(H.bm)}return B.ao(null,w)}})
return B.ap($async$kOz,w)},
nH5(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.kOm(),a7=B.d(new E.e(a5.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=a4.d6("maya")
x=B.d(a8.a.c.d6("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.xw(g,!1,g,new D.J_(a4,g,36,g,g,g),g,!1,g,g,g,B.d(new E.e(w).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g,g)
w=B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.VF(B.a([x,D.xw(g,!0,g,B5.F4,A.nGT(a8),!1,g,!1,g,g,w,g,g,g)],a4),g,a7)
a7=a8.a.c.b.b
w=B.d(new E.e(a7).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a7=new E.e(a7).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.G)
for(t=y.j,s=0;s<3;++s){r=M.iO[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.qQ(r,new B.O([q.j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.aTh(u,a7,new A.kOf(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.A
x=B.a([new D.qQ(0,B.d(new E.e(x).j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.K)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.dI(C.i.a4(o*100))
l=m+"%"
x.push(new D.qQ(o,new B.O(n.j(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.aTh(x,u,new A.kOg(a5),t,y.bk))
u=new E.e(a8.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.Q)
for(p=y.E,s=0;s<4;++s){k=H.ik[s]
q.push(new D.qQ(k,new B.O(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.aTh(q,u,new A.kOh(a5),t,y.aa))
t=a8.a.c.b.b
q=D.clz(B.d(new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),!0)
p=a5.c
n=new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.x
j=D.VF(B.a([a7,x,u,a6.$1(B.i(B.a([q,D.miK(!0,new A.kOi(a5),B.a([new D.D2(!1,B.d(new E.e(t).j(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.D2(!0,B.d(new E.e(t).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.f),p,n,y.y)],a4),C.k,g,C.b,C.j,8,C.c))],a4),20,w)
w=a8.a.c.b.b
n=B.d(new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=a5.e
i=D.VF(B.a([a6.$1(D.mCK(new A.kOj(a8),5,60,5,new A.kMw(a5),new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n)
n=a8.a.c.b.b
p=B.d(new E.e(n).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=D.VF(B.a([D.xw(g,!1,g,AJ.wv,g,!1,g,g,g,g,B.d(new E.e(n).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g,g)],a4),g,p)
p=B.d(new E.e(a8.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.aTn(B.a([a8.gj2()],a4),g,p)
a4=a8.c
a4.toString
a4=B.a4(a4,C.af,y.w).w
return A.ahm(A.mrv(a8,new F.a6(new A.kMx(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
mZ_(d){var x=d.c
x.toString
x=B.U(x,C.A)
x=x==null?null:x.gT()
if((x==null?C.w:x).a7(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
nJL(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.aTn(B.a([D.EE(Bc.Bo,x,d.giz(),x,new E.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new F.cp(d.gj2(),d.z)],y.p),x,v)
w=d.c
w.toString
w=B.a4(w,C.af,y.w).w
return A.ahm(A.mrv(d,d.kA(new A.l3P(d))),x,w.a.a>=1024,!0,v)},
mrv(d,e){var x,w,v,u=null,t=d.c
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
nIu(d,e,f,g){var x,w=null,v=new A.kWv(),u=v.$2(D.aTg(B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),D.aTg(B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w)),t=d.c
t.toString
t=B.jO(e.aFc(t),d.x,w,w)
x=d.c
x.toString
return B.i(B.a([u,v.$3$level(t,f.aFc(x),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
nJ9(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=d.a.c,i=j.z.a[4],h=j.jA("maya")
j=i==null
x=!j&&h!=null
w=d.a.c.gj9()
v=B.aO(w).l("aV<1>")
u=B.aM(new B.aV(w,new A.kYm(i),v),v.l("b4.E"))
w=d.c
w.toString
w=D.c4(w)
t=(w==null?$.c3():w).a
w=d.c
w.toString
w=D.c4(w)
s=(w==null?$.c3():w).b
r=B.iB(d.a.c.z.a[0])
w=d.c
w.toString
w=B.U(w,C.A)
w=w==null?k:w.gT()
q=(w==null?C.w:w).a7(1)
w=new A.kXS(d,i,s,x,t)
v=d.c
v.toString
v=D.c4(v)
v=D.ew(t,k,(v==null?$.c3():v).d.a.e)
p=d.a.c.b.b===H.ao?1:1.5
o=C.i.H(q,1,1.35)
p=B.ez(B.bi(D.iH(k,x?D.ew(t,t.y,8):D.jZ(t,k,8)),12*o,AR.nj),new B.q(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.Q:t.w
m=y.p
n=G.C(B.a([p,new G.au(1,C.S,B.d(o,AS.mT,k,k,k,k,k,k,k,k,s.e.u(n),k,k,k,k,k),k)],m),C.h,k,C.b,C.j,8,k,k)
p=h==null?k:h.a
o=t.w
l=d.c
l.toString
l=N.bP(l)!==O.a8?C.ad:AP.j9
p=B.a([n,N.fp(new A.kYn(x,d,h,s),k,C.dN,l,new F.ax(p,y.cb),k,new B.jy(o,t.r),y.d1)],m)
if(x)p.push(B.d(d.a.c.ci(h.d)+A.mZ_(d)+new E.e(d.a.c.b.b).oT(i.a),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))
else{if(r!=null){n=r.a
n=n[1]===H.lL&&n[3]==="maya"}else n=!1
if(n){n=d.a.c
p.push(B.d(new E.e(n.b.b).lv(r,n.d6(r.a[3])),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))}p=B.i(p,C.k,k,C.b,C.j,4,C.c)
o=d.a
if(j)j=w.$1(o.c.a.e.$0())
else{j=o.c.jG(C.eB)
j=P.lz(new A.kYo(w),d.a.c.a.e.$0(),j,y.k)}return new F.a6(new A.kYp(d,u,new A.kYI(x,d,q,u,s,t),x,new D.fk(v,new B.n(A6.Jf,B.i(B.a([p,j],m),C.k,k,C.cO,C.j,8,C.c),k),C.B,AQ.lJ)),M.j2)},
nJs(d){var x,w=$.dz(),v=B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0),u=d.a.c.jc(v),t=d.a.c.hD(v)
w=d.c
w.toString
w=D.c4(w)
if(w==null)w=$.c3()
x=d.c
x.toString
x=D.c4(x)
if(x==null)x=$.c3()
return new F.a6(new A.l_S(d,u,t,new A.l_X(w.a,d,x.b)),null)},
nIG(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=d.a.c,m=n.z.a[4]
m=m==null?o:m.b
x=e.a
w=m===x
v=n.ci(e.d)
u=w?v+A.mZ_(d)+new E.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
n=d.c
n.toString
n=D.c4(n)
t=(n==null?$.c3():n).a
n=y.O
m=d.a.c.b.b
s=e.b
r=B.d(E.b_(s,m),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=B.d(u,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=e.y
m=E.b_(s,m)
if(p)s=An.ed(o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,Ao.aP,o,new B.aK(B.dp(o,o,t.w,o,C.kB,o,o,o,o,o,o,o,o,o,o,o,o,!0,o,o,o,o,o,o,o,o),y.aY))
else s=w?An.ed(o,o,o,o,o,o,o,o,new B.aK(t.Q,y.cE),o,o,o,o,o,o,o,o,o,o,o,o,Ao.aP,o,o):o
return D.xw(p,!1,new F.ax("plan-"+x,n),new B.a2(!0,new D.VB(p,C.l,!1,o,new F.ax("today-plan-lead-"+x,n)),o),new A.kWO(d,e),!1,m+", "+u,!1,s,q,r,o,o,o)},
m9_(d){var x=0,w=B.aq(y.l),v
var $async$m9_=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(D.n6E(),$async$m9_)
case 3:v=new A.bHy(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$m9_,w)},
mtU(d){return AK.B_(new A.lrt(d),C.ad,null,C.ad,y.H)},
bQ0:function bQ0(d,e,f){this.c=d
this.d=e
this.a=f},
bQg:function bQg(){var _=this
_.e=_.d=$
_.c=_.a=null},
i8B:function i8B(d){this.a=d},
i8C:function i8C(d){this.a=d},
i96:function i96(d){this.a=d},
i97:function i97(d){this.a=d},
idy:function idy(d,e){this.a=d
this.b=e},
idd:function idd(d,e,f){this.a=d
this.b=e
this.c=f},
iaX:function iaX(d){this.a=d},
iaK:function iaK(d){this.a=d},
iaL:function iaL(d,e){this.a=d
this.b=e},
iaM:function iaM(d,e){this.a=d
this.b=e},
iaW:function iaW(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
i9z:function i9z(d,e){this.a=d
this.b=e},
i9A:function i9A(d,e){this.a=d
this.b=e},
iaN:function iaN(d,e){this.a=d
this.b=e},
iaO:function iaO(d,e){this.a=d
this.b=e},
iaP:function iaP(d,e){this.a=d
this.b=e},
iaQ:function iaQ(d,e){this.a=d
this.b=e},
iaR:function iaR(d,e){this.a=d
this.b=e},
iaT:function iaT(d,e){this.a=d
this.b=e},
iaU:function iaU(d,e){this.a=d
this.b=e},
iaV:function iaV(d){this.a=d},
d76:function d76(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
hOL:function hOL(d,e){this.a=d
this.b=e},
hOQ:function hOQ(d,e){this.a=d
this.b=e},
hOF:function hOF(d,e){this.a=d
this.b=e},
hOE:function hOE(d,e){this.a=d
this.b=e},
hOD:function hOD(d,e){this.a=d
this.b=e},
hOp:function hOp(d,e){this.a=d
this.b=e},
hO7:function hO7(d,e){this.a=d
this.b=e},
hOq:function hOq(d,e,f){this.a=d
this.b=e
this.c=f},
hO5:function hO5(d){this.a=d},
hO6:function hO6(d,e){this.a=d
this.b=e},
jF3:function jF3(d){this.a=d},
kEO:function kEO(d){this.a=d},
kEM:function kEM(d){this.a=d},
kEz:function kEz(d){this.a=d},
kEm:function kEm(d){this.a=d},
kE_:function kE_(d){this.a=d},
kDA:function kDA(d){this.a=d},
kDz:function kDz(d,e){this.a=d
this.b=e},
kDx:function kDx(){},
kDv:function kDv(d,e){this.a=d
this.b=e},
kCU:function kCU(d,e){this.a=d
this.b=e},
kDy:function kDy(d){this.a=d},
kyY:function kyY(d){this.a=d},
kAe:function kAe(){},
kCo:function kCo(d){this.a=d},
kB4:function kB4(d){this.a=d},
kCp:function kCp(d,e){this.a=d
this.b=e},
kB3:function kB3(d){this.a=d},
kCq:function kCq(d){this.a=d},
kB2:function kB2(){},
kCr:function kCr(d,e){this.a=d
this.b=e},
kB1:function kB1(d){this.a=d},
kCs:function kCs(d,e){this.a=d
this.b=e},
kB0:function kB0(d){this.a=d},
kCt:function kCt(d){this.a=d},
kCu:function kCu(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kB_:function kB_(d,e){this.a=d
this.b=e},
kui:function kui(d){this.a=d},
kuj:function kuj(d,e){this.a=d
this.b=e},
kuk:function kuk(d,e,f){this.a=d
this.b=e
this.c=f},
ku0:function ku0(d,e,f){this.a=d
this.b=e
this.c=f},
kul:function kul(d,e){this.a=d
this.b=e},
ktn:function ktn(d){this.a=d},
ktp:function ktp(){},
ktq:function ktq(d,e,f){this.a=d
this.b=e
this.c=f},
ksZ:function ksZ(d,e,f){this.a=d
this.b=e
this.c=f},
ktr:function ktr(d,e){this.a=d
this.b=e},
kts:function kts(d,e){this.a=d
this.b=e},
kuI:function kuI(d,e){this.a=d
this.b=e},
kA1:function kA1(d,e){this.a=d
this.b=e},
kzS:function kzS(d,e){this.a=d
this.b=e},
kzy:function kzy(d){this.a=d},
kzq:function kzq(d,e){this.a=d
this.b=e},
kzz:function kzz(d,e,f){this.a=d
this.b=e
this.c=f},
kyH:function kyH(d){this.a=d},
kxa:function kxa(d,e){this.a=d
this.b=e},
kwR:function kwR(d,e){this.a=d
this.b=e},
kwr:function kwr(d,e,f){this.a=d
this.b=e
this.c=f},
kw3:function kw3(d,e){this.a=d
this.b=e},
kvx:function kvx(d,e){this.a=d
this.b=e},
kw4:function kw4(d,e){this.a=d
this.b=e},
kvw:function kvw(d,e){this.a=d
this.b=e},
kw5:function kw5(d,e){this.a=d
this.b=e},
kvv:function kvv(d,e){this.a=d
this.b=e},
kw7:function kw7(d,e){this.a=d
this.b=e},
kvu:function kvu(d,e){this.a=d
this.b=e},
kx9:function kx9(d,e){this.a=d
this.b=e},
kwS:function kwS(d,e){this.a=d
this.b=e},
kwT:function kwT(d,e,f){this.a=d
this.b=e
this.c=f},
kws:function kws(d){this.a=d},
lji:function lji(d){this.a=d},
bgL:function bgL(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
cX6:function cX6(d,e,f,g){var _=this
_.b=d
_.c=e
_.d=f
_.a=g},
lqQ:function lqQ(d,e,f){this.a=d
this.b=e
this.c=f},
lqo:function lqo(d,e){this.a=d
this.b=e},
lqR:function lqR(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lqm:function lqm(d,e){this.a=d
this.b=e},
lqn:function lqn(d){this.a=d},
kPm:function kPm(d){this.a=d},
kPn:function kPn(d,e,f){this.a=d
this.b=e
this.c=f},
kP4:function kP4(d,e,f){this.a=d
this.b=e
this.c=f},
kK8:function kK8(d){this.a=d},
kK9:function kK9(d,e){this.a=d
this.b=e},
kKa:function kKa(d){this.a=d},
kJx:function kJx(d,e){this.a=d
this.b=e},
kJv:function kJv(d){this.a=d},
kPz:function kPz(d){this.a=d},
kLj:function kLj(d){this.a=d},
kKS:function kKS(d,e){this.a=d
this.b=e},
kKR:function kKR(d,e){this.a=d
this.b=e},
kKF:function kKF(d,e){this.a=d
this.b=e},
kLr:function kLr(d){this.a=d},
kP_:function kP_(d){this.a=d},
kOH:function kOH(d){this.a=d},
kOI:function kOI(d){this.a=d},
kOm:function kOm(){},
kOf:function kOf(d){this.a=d},
kMi:function kMi(d,e){this.a=d
this.b=e},
kOg:function kOg(d){this.a=d},
kMh:function kMh(d,e){this.a=d
this.b=e},
kOh:function kOh(d){this.a=d},
kMg:function kMg(d,e){this.a=d
this.b=e},
kOi:function kOi(d){this.a=d},
kMf:function kMf(d,e){this.a=d
this.b=e},
kOj:function kOj(d){this.a=d},
kMw:function kMw(d){this.a=d},
kMd:function kMd(d,e){this.a=d
this.b=e},
kMx:function kMx(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aNB:function aNB(d,e){this.c=d
this.a=e},
bQH:function bQH(){this.d=$
this.c=this.a=null},
igf:function igf(d){this.a=d},
ifX:function ifX(d){this.a=d},
ifw:function ifw(d,e){this.a=d
this.b=e},
ifW:function ifW(d){this.a=d},
ifx:function ifx(d,e){this.a=d
this.b=e},
ifY:function ifY(d){this.a=d},
ifv:function ifv(d,e){this.a=d
this.b=e},
l3P:function l3P(d){this.a=d},
l2T:function l2T(d){this.a=d},
l2g:function l2g(){},
l2h:function l2h(d){this.a=d},
l2i:function l2i(d){this.a=d},
l2j:function l2j(d,e){this.a=d
this.b=e},
l2l:function l2l(d,e){this.a=d
this.b=e},
l3c:function l3c(){},
kWv:function kWv(){},
kYm:function kYm(d){this.a=d},
kYI:function kYI(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
kZh:function kZh(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
kYU:function kYU(d){this.a=d},
kZ_:function kZ_(d){this.a=d},
kYW:function kYW(d){this.a=d},
kYL:function kYL(d){this.a=d},
kYV:function kYV(d,e,f){this.a=d
this.b=e
this.c=f},
kYX:function kYX(d,e){this.a=d
this.b=e},
kYY:function kYY(d,e){this.a=d
this.b=e},
kXS:function kXS(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kYn:function kYn(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kYo:function kYo(d){this.a=d},
kYp:function kYp(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
l_X:function l_X(d,e,f){this.a=d
this.b=e
this.c=f},
l_S:function l_S(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kWO:function kWO(d,e){this.a=d
this.b=e},
TR:function TR(d,e,f){this.c=d
this.d=e
this.a=f},
d6Q:function d6Q(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
hNe:function hNe(){},
dci:function dci(d,e,f){this.c=d
this.d=e
this.a=f},
i2a:function i2a(d,e,f){this.a=d
this.b=e
this.c=f},
d63:function d63(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
bj0:function bj0(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lfo:function lfo(){},
lf8:function lf8(d){this.a=d},
leN:function leN(d){this.a=d},
leO:function leO(d){this.a=d},
leQ:function leQ(d){this.a=d},
lg2:function lg2(d,e){this.a=d
this.b=e},
ldR:function ldR(d){this.a=d},
ldx:function ldx(d){this.a=d},
ldB:function ldB(d){this.a=d},
ldy:function ldy(d){this.a=d},
ldz:function ldz(d){this.a=d},
dVH:function dVH(d,e){this.c=d
this.a=e},
bHy:function bHy(d,e){this.c=d
this.a=e},
dVv:function dVv(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
k8M:function k8M(d){this.a=d},
k8N:function k8N(d){this.a=d},
k8O:function k8O(d){this.a=d},
k8K:function k8K(d){this.a=d},
k8L:function k8L(d){this.a=d},
k8J:function k8J(d,e){this.a=d
this.b=e},
k8I:function k8I(d){this.a=d},
k8H:function k8H(d){this.a=d},
lrt:function lrt(d){this.a=d},
ca8:function ca8(d,e){this.c=d
this.a=e},
ahm(d,e,f,g,h){return new D.Pn(d,h,e,g,f,null)},
miL(d,e,f,g,h,i,j){return new D.Pp(g,i,j,d,h,!0,e,null,null,f,null)}},L,D,K,Au,Y,A4,A5,F,A6,A7,Av,V,Aw,Ax,Ay,Az,AA,A8,AB,AC,AD,AE,AF,AG,AH,A9,AI,W,Z,AJ,Aa,AK,A_,AL,P,AM,M,E,X,R,A0,Ab,AN,Ac,AO,H,AP,Ad,S,Ae,Af,A1,AQ,Ag,AR,AS,AT,Ah,AU,N,AV,T,Q,AW,AX,AY,AZ,B_,B0,Ai,Aj,Ak,B1,G,I,B2,O,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Al,Bc,Am,Bd,Be,Bf,Bg,A2,A3,Bh,Bi,Bj,U,Bk,Bl,An,Ao
J=c[1]
B=c[0]
C=c[2]
Ap=c[983]
Aq=c[984]
Ar=c[986]
As=c[563]
At=c[156]
A=a.updateHolder(c[33],A)
L=c[992]
D=c[57]
K=c[620]
Au=c[995]
Y=c[353]
A4=c[1001]
A5=c[994]
F=c[343]
A6=c[1003]
A7=c[993]
Av=c[1002]
V=c[999]
Aw=c[898]
Ax=c[1005]
Ay=c[1000]
Az=c[1004]
AA=c[991]
A8=c[998]
AB=c[1006]
AC=c[1007]
AD=c[875]
AE=c[764]
AF=c[390]
AG=c[997]
AH=c[1008]
A9=c[438]
AI=c[957]
W=c[342]
Z=c[401]
AJ=c[715]
Aa=c[579]
AK=c[336]
A_=c[375]
AL=c[996]
P=c[226]
AM=c[171]
M=c[921]
E=c[233]
X=c[306]
R=c[181]
A0=c[268]
Ab=c[434]
AN=c[207]
Ac=c[309]
AO=c[498]
H=c[918]
AP=c[631]
Ad=c[332]
S=c[206]
Ae=c[924]
Af=c[165]
A1=c[195]
AQ=c[953]
Ag=c[670]
AR=c[950]
AS=c[951]
AT=c[337]
Ah=c[952]
AU=c[725]
N=c[328]
AV=c[164]
T=c[325]
Q=c[354]
AW=c[202]
AX=c[949]
AY=c[927]
AZ=c[926]
B_=c[366]
B0=c[928]
Ai=c[247]
Aj=c[861]
Ak=c[297]
B1=c[194]
G=c[341]
I=c[363]
B2=c[255]
O=c[346]
B3=c[223]
B4=c[215]
B5=c[948]
B6=c[205]
B7=c[937]
B8=c[938]
B9=c[298]
Ba=c[143]
Bb=c[962]
Al=c[954]
Bc=c[955]
Am=c[481]
Bd=c[967]
Be=c[960]
Bf=c[520]
Bg=c[618]
A2=c[970]
A3=c[971]
Bh=c[972]
Bi=c[203]
Bj=c[148]
U=c[595]
Bk=c[163]
Bl=c[932]
An=c[313]
Ao=c[365]
A.clH.prototype={
h(d){var x,w,v,u,t,s,r,q=null,p=D.c4(d)
if(p==null)p=$.c3()
x=p.a
w=new X.v(B.a([null,p.cz],y.L),C.l)
v=w.gO()
u=v==null?q:v
if(u==null){v=x.dx.v(0,this.d)
v.toString
u=v}t=D.LE(w,36)
v=D.hp(D.ew(x,u,t*0.36),p,w,Aa.ap,q)
s=w.gao()
if(s==null)s=t*0.5
r=w.gP()
if(r==null)r=x.j3(u)
return B.bi(new D.fk(v,B.R(B.bB(this.c,new B.bf(s,q,q,q,q,r,q,q,q)),q,q),C.B,q),t,q)}}
A.cmb.prototype={
h(d){var x,w,v,u,t,s,r=this,q=null,p=D.c4(d)
if(p==null)p=$.c3()
x=p.a
w=new A.eyS(p)
v=B.U(d,C.A)
v=v==null?q:v.gT()
u=Math.max(0,w.$1(v==null?C.w:v)-w.$1(C.w))
w=p.c
w=Math.max(16,48+w.b*w.c)
t=w+u
s=new X.v(B.a([null,p.aG],y.L),C.l).gG()
v=r.e
return D.ahi(N.q6(q,!1,new A.eyP(r,p,t,!0,x),new A.eyQ(p,s,x),q,r.d,q,new A.eyR(!0,t,w-12+u,x,p,s),v,!1,r.c),!0,q,q,r.x,q,q,q,q,v)}}
A.clA.prototype={
h(d){var x,w,v,u,t,s,r=null,q=D.c4(d)
if(q==null)q=$.c3()
x=B.a([null,q.cH],y.L)
w=B.af(y.C)
w.E(0,A_.aa)
v=new X.v(x,w)
u=q.b.f.I(v.gG())
t=v.V(d.q(y.I).w)
if(t==null)t=new B.ai(16,8,16,0)
s=B.d(this.f,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(s!=null)return new B.n(t,B.J(r,r,r,D.nC(s,u.u(q.a.ax),new A.ewh(),r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)
return C.an}}
A.bQ0.prototype={
p(){return new A.bQg()}}
A.bQg.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.b_(x.as.b.b,w)
v=this.d=new G.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
gj0(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.b_(x.as.b.c,w)
v=this.e=new G.cB(new B.dC(w,C.cJ,C.bF),$.a3())}return v},
m(){var x=this.geo(),w=$.a3()
x.k1$=w
x.id$=0
x=this.gj0()
x.k1$=w
x.id$=0
this.R()},
cbr(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jS(u.d).length===0)return D.VA(D.ahr(C.aE,AA.ww,v,K.DC,B.d(new E.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)),v,v,v)
u=w.c
u.toString
x=D.c4(u)
if(x==null)x=$.c3()
u=w.a
return new P.re(u.c.a.c,u.d,new A.i8B(x),new A.i8C(w),M.kZ,v)},
b1V(){return new B1.tz(new A.i96(this),new A.i97(this),null)},
cj(){var x=0,w=B.aq(y.H),v=this
var $async$cj=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cR(),$async$cj)
case 2:if(e&&v.c!=null)v.a.c.a.c.fv(null)
return B.ao(null,w)}})
return B.ap($async$cj,w)},
h(d){return new B.bx(new A.idy(this,d),null,this.a.c.a.c,null)}}
A.d76.prototype={
h(d){var x=this,w=null
return D.xw(w,!1,w,w,new A.hOL(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,x.c.h2(x.e))}}
A.bgL.prototype={
h(d){var x,w,v,u,t=null,s=D.c4(d),r=(s==null?$.c3():s).a
s=this.c
x=this.d
w=s?0:-72
v=x?0:-72
u=D.c4(d)
w=B.dH(v,new D.fk(D.ew(r,t,(u==null?$.c3():u).d.a.e),t,C.B,t),t,t,0,0,w,t)
v=y.p
u=B.a([],v)
if(!s)u.push(L.bl9)
u.push(this.e)
return B.e7(new B.ad(C.N,t,C.a0,C.B,B.a([w,B.bB(B.i(u,C.k,t,C.b,C.f,0,C.c),new B.bf(t,t,t,t,t,r.w,t,t,t))],v),t),C.n,new A.cX6(s,x,72,t))}}
A.cX6.prototype={
jp(d){var x=this.d,w=-x,v=this.b?w:0,u=d.b
if(this.c)u+=x
return new B.F(w,v,d.a+x,u)},
jU(d){return d.b!==this.b||d.c!==this.c||d.d!==this.d}}
A.aNB.prototype={
p(){return new A.bQH()}}
A.bQH.prototype={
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
h(d){return new B.bx(new A.igf(this),null,this.gcn(),null)}}
A.TR.prototype={
aFc(d){var x,w,v,u,t,s,r,q,p,o,n=D.c4(d)
if(n==null)n=$.c3()
x=this.d
w=B.iB(x)
v=w instanceof D.EF&&w.e!=null?64:20
u=D.c4(d)
if(u==null)u=$.c3()
u=D.ew(n.a,null,u.d.a.e)
t=y.p
s=B.a([],t)
for(x=F.a0(x,0,y.l),r=J.P(x.a),x=x.b,q=new F.a1(r,x);q.B();){p=q.c
p=p>=0?new B.w(x+p,r.gF()):B.M(B.X())
o=B.a([],t)
if(p.a>0)o.push(new D.Pk(v,20,null))
o.push(p.b)
C.d.D(s,o)}return new D.fk(u,B.i(s,C.k,null,C.b,C.f,0,C.c),C.B,this.a)},
h(d){var x=null
return D.VF(this.d,x,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.d6Q.prototype={
h(b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8=null,a9=D.c4(b0)
if(a9==null)a9=$.c3()
x=a9.a
w=$.dz()
v=B.T(B.am(w),B.aw(w),B.aF(w)+(1-B.b8(w)),0,0,0,0)
u=this.d
t=C.d.aL(u,0,new A.hNe())
s=t<=0?60:C.i.a4(N.Rw(1,!0,t/60,0,0,2).d*60)
r=D.c4(b0)
r=D.ew(x,a8,(r==null?$.c3():r).d.a.e)
q=this.c
p=a9.b.r
o=x.w
n=B.d(q.b4(s),a8,a8,a8,a8,a8,a8,a8,a8,a8,p.u(o),a8,a8,a8,a8,a8)
m=y.p
l=B.a([],m)
for(u=F.a0(u,0,y.q),k=J.P(u.a),u=u.b,j=new F.a1(k,u),i=y.O,h=this.e,g=x.r,f=q.a===H.ao,e=w.a,d=w.b,w=w.c;j.B();){a0=j.c
a0=a0>=0?new B.w(u+a0,k.gF()):B.M(B.X())
a1=a0.a
a2=a0.b
a0=B.T(B.am(v),B.aw(v),B.aF(v)+a1,0,0,0,0)
a0=q.gcw()[B.b8(a0)-1]
a3=q.b4(a2)
a4=""+a1
a5=B.T(B.am(v),B.aw(v),B.aF(v)+a1,0,0,0,0)
a5=a5.a===e&&a5.b===d&&a5.c===w
if(h){a6=B.T(B.am(v),B.aw(v),B.aF(v)+a1,0,0,0,0)
a6=(f?H.cq[B.b8(a6)-1]:q.gcw()[B.b8(a6)-1])[0]}else{a6=B.T(B.am(v),B.aw(v),B.aF(v)+a1,0,0,0,0)
a6=f?H.cq[B.b8(a6)-1]:q.gcw()[B.b8(a6)-1]}a7=B.T(B.am(v),B.aw(v),B.aF(v)+a1,0,0,0,0)
a4=B.i(B.a([new G.bv(1,C.a9,new A.dci(a2/s,a5,new F.ax("today-day-slot-"+a4,i)),a8),new B.O(a6,a8,p.u(a7.a===e&&a7.b===d&&a7.c===w?g:o),a8,a8,a8,a8,a8,a8,a8,1,a8,a8,a8,a8,a8,new F.ax("today-day-label-"+a4,i))],m),C.h,a8,C.b,C.j,6,C.c)
l.push(new G.bv(1,C.a9,new B.dg(new B.hj(a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a0+", "+a3,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,C.o,a8,a8,a8,a8),!1,!1,a8,!0,!1,a4,a8),a8))}return new D.fk(r,new B.n(Ag.eI,B.i(B.a([n,G.Q(G.C(l,C.k,A2.zU,C.b,C.j,0,a8,a8),1)],m),C.k,a8,C.b,C.j,4,C.c),a8),C.B,M.j3)}}
A.dci.prototype={
h(d){var x=null,w=D.c4(d),v=(w==null?$.c3():w).a
return B.R(new B.u(16,x,new F.a6(new A.i2a(this,v,this.d?v.Q:AV.r6(v.y,B.a([v.f],y.bT),3.1)),x),x),x,x)}}
A.d63.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=D.c4(d)
if(q==null)q=$.c3()
x=q.a
w=s.d
v=w||s.e?D.cf5(x):x.f
u=D.c4(d)
v=D.ew(x,v,(u==null?$.c3():u).d.a.d-4).jr(0.25)
t=v.cnA(w?0.25:0,0)
v=B.a([G.Q(B.d(s.c,r,r,r,r,r,r,r,r,r,q.b.d.u(x.r),r,r,r,r,r),1)],y.p)
if(w){w=s.f?A7.ayv:A7.ay9
v.push(B.b2(w,r,r,x.Q,r,r,r,r,r,r,r,16,r,r))}return D.iH(new B.n(C.dy,G.C(v,C.h,r,C.b,C.j,8,r,r),r),t)}}
A.bj0.prototype={
gfL(){var x=this.d
return x===$?this.d=AM.B1(new A.lfo()):x},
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
return B.ae(D.cfG(new A.lf8(r),p,y.y),$async$cR)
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
bJ(d){return this.bhG(d)},
bhG(d){var x=0,w=B.aq(y.H),v,u=this,t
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
dE(d){return this.czj(d)},
czj(d){var x=0,w=B.aq(y.H),v=this,u,t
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
hC(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===H.dg){w=w.as
w=(w==null?null:w.gi8())===!0&&x.a.c.jI()}else w=v
else w=v
else w=v
if(w){AN.xl()
w=x.gfL()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
D.mbk(w,new E.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eK(){var x=0,w=B.aq(y.H),v=this,u
var $async$eK=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bJ(H.bm),$async$eK)
case 2:if(v.c!=null&&v.a.c.r===H.bm){u=v.a.c
u.fm(H.bm)
u.CW=0
u.X()}return B.ao(null,w)}})
return B.ap($async$eK,w)},
ig(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=new E.e(n.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.u)
for(v=0;v<4;++v){u=H.bN[v]
t=new E.e(p.a.c.b.b)
s=u.a
w.push(new D.LC([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],new A.lg2(p,u),new B.bZ(A5.qT[s],o,o,o,o,o,o,o,o,o,o,o,o,o),o))}t=new E.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
s=B.b2(U.fm,o,o,o,o,o,o,o,o,o,o,o,o,o)
w.push(new D.LC(t,A.kL7(p),s,o))
w.push(new D.LC(new E.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.giz(),B.b2(AX.o8,o,o,o,o,o,o,o,o,o,o,o,o,o),o))
t=p.a.c
if(t.as!=null){t=new E.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=B.b2(U.cM,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=p.c
r.toString
q=R.eP()
w.push(new D.LC(t,p.giq(),s,A0.iG(r,new B.cI(C.cZ,!R.eP(),!1,!1,q,C.aO),!0)))}D.nbB(x,w,n)},
gj2(){var x,w=new E.e(this.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=R.eP()
return D.EE(Am.jf,null,this.glm(),null,w+"  "+A0.iG(v,new B.cI(C.fd,!R.eP(),!1,!1,x,C.aO),!0))},
kA(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b2(Au.EX,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new E.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new E.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=D.VA(D.ahr(B.a([D.kr(B.d(N.S(u).gi4(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Al.uC,!1,s,r.gea())],y.p),x,w,K.ai1,v),s,s,s)
r=v
break
case 0:r=new E.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(L.e83)
r=B.J(s,s,s,D.VF(x,s,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bx(new A.ldR(this),null,this.a.c,null)}}
A.dVH.prototype={
h(d){var x,w,v=null,u="Stint",t=D.c4(d)
if(t==null)t=$.c3()
x=t.a
w=B.bi(new D.fk(D.ew(x,x.y,18),B.R(B.b2(B8.qB,v,v,x.z,v,v,v,v,v,v,v,19,v,v),v,v),C.B,v),36,v)
if(!this.c)return B.J(v,v,v,w,!1,v,v,v,v,v,!1,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
return B.J(v,v,v,G.C(B.a([w,new G.au(1,C.S,B.d(u,v,v,v,v,v,v,v,v,v,t.b.c.u(x.r),v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bHy.prototype={
p(){return new A.dVv(new B.ak(null,y.t))}}
A.dVv.prototype={
gfZ(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pd()
w=P.v6(x,v.a.c,$.nhb())
w.dt()
v.d!==$&&B.aJ()
v.d=w
u=w}return u},
m(){this.gfZ().m()
this.R()},
h(d){return new B.bx(new A.k8M(this),null,this.gfZ().b,null)}}
A.ca8.prototype={
p(){var x=null,w=y.cl
return new A.bj0(new G.cB(I.bt,$.a3()),new B.ak(x,y.r),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
var z=a.updateTypes(["~(ki)","a0k(c)","z(h7)","~()","bI<~>()","ev(c,E)","a6()","Ko(c)","zp(c)","ba(c,cB,~()?)","a6(c,b?)","kz<l>(c,E)","ahk<~>(b(c))","Pn(c)","ky<a8?>(c,b?)","iS(c,jv)","aT4()","BS(c,E)","bgL(c,x)","ahj(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dV?,l,+(l,l,l,l)),z,ji))","VH(c,~(),z)","aTb(c)","fg(c)","~(eo)","~(en)","hz(c,E)","hz(c)","~(ep)","aNB(c)","hr(c,b?)","~(ek)","l(r,fz)","~(eN?)","TR(c,iI<aX>)","~(bY)","ahs(c,e1)","t(c,bY,W<V>)","b(l,l,l,vo)","fk(c,E)","~(eN)","a0q(b)","zp(c,E)","ahf(c,b?)","GH(dE)","~(eR)"])
A.eyS.prototype={
$1(d){var x=null,w=B.cz(x,x,x,x,B.b9(x,x,x,x,x,x,x,x,x,this.a.b.d,"0"),C.W,C.T,x,d,C.Q),v=w.ka().gaW()
w.m()
return v},
$S:683}
A.eyP.prototype={
$3(d,e,f){var x,w,v,u=this,t=null,s=u.b,r=B.a([null,s.aG],y.L),q=y.C,p=B.aT(e,q),o=u.a.x==null
if(o)x=N.c7(d)
else x=!0
if(x)p.E(0,A_.aa)
w=new X.v(r,p)
r=D.pz(w,B.dn(u.c,t))
p=e.k(0,C.I)
q=B.aT(e,q)
if(o)o=N.c7(d)
else o=!0
if(o)q.E(0,A_.aa)
o=w.gO()
s=D.hp(D.Or(s,q,w.gad(),o,t),s,w,Aa.ap,t)
o=w.V(d.q(y.I).w)
q=o==null?C.cU:o
o=G.Q(new B.a7(C.F,t,t,f,t),1)
x=w.gao()
if(x==null)x=18
v=u.e
return new B.t(r,new D.VJ(s,!p,new B.n(q,G.C(B.a([o,Ab.aC,D.pq(d,AL.et,u.d?v.w:v.x,x),Ab.aC],y.p),C.h,t,C.b,C.j,0,t,t),t),t),t)},
$S:436}
A.eyQ.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.d.I(this.b).u(this.c.w),x,x,x,x,x)},
$S:61}
A.eyR.prototype={
$2(d,e){var x=this,w=null,v=e.d.k(0,C.t),u=x.a,t=u?C.b5:C.a2,s=N.bd(d),r=x.d,q=v?D.mtt(r,C.l,w).kL(10):D.ew(r,w,10).jr(0.25).b9H(r.d.C(0),0,0,0),p=x.e.b.d.I(x.f)
if(!u)u=r.x
else u=e.c?r.w:r.r
return B.c2(new B.t(new B.E(s.a.a,1/0,0,1/0),new B.u(w,x.b,B.R(new B.u(w,x.c,D.iH(new B.n(C.cz,B.R(B.d(e.b,w,w,w,w,w,w,w,w,w,p.cN(u,Y.a5),w,w,w,w,w),w,1),w),q),w),w,1),w),w),t,w,w,w,w,w,!0)},
$S:z+15}
A.ewh.prototype={
$2(d,e){var x=null
return B.d(d,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x)},
$S:25}
A.i8B.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.e.u(w.a.w),C.a1,x,x,x,x)},
$S:61}
A.i8C.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.b_(t[5],u)
x=t[2]
w=x==="maya"?O.cC:O.fp
x=v.d6(x)
v=t[0]
return D.nlG(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.i96.prototype={
$1(d){var x=this.a.a
return x.c.a.c.ms(x.d,d)},
$S:1}
A.i97.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return G.C(B.a([G.Q(D.bp1(e,!0,x,x,x,x,x,x,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,x,x,x,!1,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,I.bf,x),1),D.EE(AI.pK,x,f,x,new E.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.ct,x,C.b,C.j,8,x,x)},
$S:z+9}
A.idy.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.idd(x,v,this.b),null,v,null)},
$S:11}
A.idd.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2=this.a,a3=this.b,a4=a2.a.c.a.c.jS(a3.b.a),a5=a2.a.c.a.c.x===H.h8,a6=B.a4(this.c,C.af,y.w).w.a.a>=600,a7=a3.b,a8=a3.c?a3.jB(new E.e(a2.a.c.a.c.b.b)):C.dI,a9=a2.a,b0=a9.c,b1=D.aTn(C.aE,a2.gik(),B.d(new E.e(b0.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h))
if(a5){b0=a6?h:a2.b1V()
x=b0
b0=a9
a9=x}else{a9=b0.c
a9.toString
b0=R.eP()
b0=A0.iG(a9,new B.cI(C.cZ,!R.eP(),!1,!1,b0,C.aO),!0)
a9=a3.gi8()?a2.a.c.giq():h
w=a2.a
b0=D.miP(D.J0(!1,B.d(new E.e(w.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),AG.oS,h,a9),b0)
a9=b0
b0=w}b0=b0.c.a.c
w=b0.x
b0=b0.b.b
v=y.p
b0=B.a([D.miN(new A.iaK(a2),w.a,B.a([B.d(new E.e(b0).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new E.e(b0).q8(a4.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a5){a3=B.a([a2.cbr()],v)
if(a6)a3.push(a2.b1V())
C.d.D(b0,a3)}else{w=D.eyw(B.d(a7.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.b2(A8.ayx,h,h,h,h,h,h,h,h,h,h,h,h,h),K.As)
u=new E.e(a2.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=D.bp1(a2.geo(),!0,h,a8.v(0,"title"),h,h,h,h,h,h,h,u,h,1,h,new A.iaL(a2,a3),h,h,!1,h,h,I.bf,h)
t=new E.e(a2.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=D.miO(a2.gj0(),h,h,t,7,3,new A.iaM(a2,a3))
s=new E.e(a2.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.T(2020,1,1,0,0,0,0)
q=B.T(2040,12,31,0,0,0,0)
q=D.mCy($.dz(),a8.v(0,"due"),r,s,q,a3.grr(),a7.f)
s=D.clz(B.d(new E.e(a2.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
r=C.q.H(a7.r,5,480)
r=B.a([s,new B.a7(C.F,h,h,D.mCH(480,5,new A.iaN(a3,a7),new E.e(a2.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),5,r,112),h)],v)
p=a8.v(0,"estimate")
if(p!=null)r.push(new A.clA(p,h))
s=B.i(r,C.k,h,C.b,C.j,8,C.c)
r=a2.a.c.a.c.b.b
o=D.clz(B.d(new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
r=new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.T)
for(m=y.D,l=0;l<3;++l){k=M.jn[l]
j=new E.e(a2.a.c.a.c.b.b)
n.push(new D.D2(k,new B.O([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=B.i(B.a([o,D.miK(!0,new A.iaO(a3,a7),n,a7.w,r,y.W)],v),C.k,h,C.b,C.j,8,C.c)
o=D.clz(B.d(new E.e(a2.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
n=B.a([],v)
for(m=a7.x.a,l=0;l<3;++l){i=H.i_[l]
j=new E.e(a2.a.c.a.c.b.b)
n.push(new D.ahh(new B.O([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iaP(a3,i),h))}o=B.i(B.a([o,Ak.i2(n,I.au,8,8)],v),C.v,h,C.b,C.j,8,C.c)
n=a2.a.c.a.c.b.b
m=a7.y
j=a7.z
n=B.a([D.xw(m,!1,h,h,new A.iaQ(a3,a7),!1,h,!1,h,h,B.d(new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,new B.a2(!0,new B.h8(!0,D.mCu(new A.iaR(a3,a7),h,m),h),h),h),D.xw(h,!1,h,h,new A.iaT(a3,a7),!1,h,!1,h,h,B.d(new E.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),j,new B.a2(!0,new B.h8(!0,D.mCQ(new A.iaU(a3,a7),h,j),h),h),h)],v)
if(j){m=a2.a.c.a.c.b.b
n.push(new A.d76(new E.e(m),new E.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a7.Q,new A.iaV(a3),h))}C.d.D(b0,B.a([new B.a7(C.F,h,h,w,h),u,t,new F.a6(new A.iaW(a2,a7,a8,a3),h),q,s,r,o,D.VF(n,h,h)],v))}return G.q4(!1,A.ahm(B.i(b0,C.k,h,C.b,C.j,20,C.c),a9,!1,!0,b1),new A.iaX(a2),y.X)},
$S:z+14}
A.iaX.prototype={
$2(d,e){if(!d)this.a.cj()},
$S:83}
A.iaK.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=Be.lX[d]
x.X()
return null},
$S:2}
A.iaL.prototype={
$1(d){return this.b.pq(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iaM.prototype={
$1(d){return this.b.pm(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iaW.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.U(d,C.A)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a7(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new E.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=y.s
s=B.a([],t)
for(r=0;r<3;++r)s.push(H.bn[r].a)
q=m.c
p=m.d
o=y.N
s=D.miF(x.a.c.a.c.gl3(),q.v(0,"project"),l,v,new A.i9z(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new E.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new E.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(H.bX[r].a)
return G.bg(I.L,B.a([new B.u(k,l,s,l),new B.u(k,l,D.miF(x.a.c.a.c.gl2(),q.v(0,"assignee"),v,n,new A.i9A(p,u),t,!0,u.e,o),l)],y.p),I.au,C.x,I.L,20,16,l)},
$S:z+5}
A.i9z.prototype={
$1(d){var x=this.a
x.b=this.b.p7(d)
x.X()
return null},
$S:1}
A.i9A.prototype={
$1(d){var x=this.a
x.b=this.b.p0(d)
x.X()
return null},
$S:1}
A.iaN.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.p5(C.i.a4(d))
x.X()}},
$S:97}
A.iaO.prototype={
$1(d){var x=this.a
x.b=this.b.p6(d)
x.X()
return null},
$S:z+27}
A.iaP.prototype={
$1(d){return this.a.o2(this.b)},
$S:3}
A.iaQ.prototype={
$0(){var x=this.a,w=this.b
x.b=w.nR(!w.y)
x.X()
return null},
$S:0}
A.iaR.prototype={
$1(d){var x=this.a
x.b=this.b.nR(d===!0)
x.X()
return null},
$S:26}
A.iaT.prototype={
$0(){var x=this.a,w=this.b
x.b=w.ob(!w.z)
x.X()
return null},
$S:0}
A.iaU.prototype={
$1(d){var x=this.a
x.b=this.b.ob(d)
x.X()
return null},
$S:3}
A.iaV.prototype={
$1(d){var x=this.a
x.b=x.b.p8(d)
x.X()
return null},
$S:2}
A.hOL.prototype={
$0(){return this.bgN()},
bgN(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:r={}
q=v.a
p=q.e
r.a=new N.eN(C.q.cs(p,60),C.q.a5(p,60),0)
p=new A.hOQ(r,q)
u=v.b
t=y.aX
x=B.a4(u,C.af,y.w).w.a.a<600?2:4
break
case 2:x=5
return B.ae(D.mwL(p,u,new A.hOp(r,q),q.d,t),$async$$0)
case 5:x=3
break
case 4:x=6
return B.ae(D.cfG(new A.hOq(r,q,p),u,t),$async$$0)
case 6:case 3:s=e
if(s!=null&&u.e!=null)q.f.$1(s.a*60+s.b)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.hOQ.prototype={
$1(d){return new Ai.fg(new A.hOF(this.a,this.b),null)},
$S:7}
A.hOF.prototype={
$2(d,e){var x=this.a
return B.R(D.mCS(1,new A.hOE(x,e),this.b.d,x.a),null,null)},
$S:675}
A.hOE.prototype={
$1(d){return this.b.$1(new A.hOD(this.a,d))},
$S:z+39}
A.hOD.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.hOp.prototype={
$1(d){var x=null
return D.J0(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.hO7(this.a,d))},
$S:z+8}
A.hO7.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x)
return null},
$S:0}
A.hOq.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return D.boz(B.a([new D.AB(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.hO5(d),!1,!1),new D.AB(B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.hO6(this.a,d),!0,!1)],y.i),u,v)},
$S:z+1}
A.hO5.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.hO6.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x)
return null},
$S:0}
A.jF3.prototype={
$1(d){return new E.e(this.a.a.c.b.b).b4(C.i.a4(d))},
$S:4}
A.kEO.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iN()},
$S:95}
A.kEM.prototype={
$1(d){return A.mtU(new A.kEz(this.a))},
$S:93}
A.kEz.prototype={
$1(d){var x=this.a
return new B.bx(new A.kEm(x),null,x.a.c,null)},
$S:136}
A.kEm.prototype={
$2(d,e){return new F.a6(new A.kE_(this.a),null)},
$S:z+10}
A.kE_.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return S.wK(new A.kDv(w,x),new A.kDx(),new A.kDy(w),new A.kDz(w,x),462,new A.kDA(w),v,null,y.N)},
$S:z+11}
A.kDA.prototype={
$1(d){if(d==null)this.a.a.c.fv(null)},
$S:63}
A.kDz.prototype={
$1(d){var x=this.a
return x.gfL().tz(A.nGc(x),this.b)},
$S:7}
A.kDx.prototype={
$1(d){return D.miI(d,null,y.H)},
$S:z+12}
A.kDv.prototype={
$2(d,e){var x=this.a
return x.gfL().tm(new F.a6(new A.kCU(e,x),null),this.b)},
$S:92}
A.kCU.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bQ0(this.b,x,new F.ax(x,y.O))}return x},
$S:10}
A.kDy.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=D.aTn(C.aE,v,B.d(new E.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===M.ex&&t.gjD().length!==0
x=B.b2(B7.ux,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new E.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.ahm(A.nLQ(B2.pM(D.ahr(C.aE,x,B.d(new E.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),K.DC,w),!1,!1,!1,t)),v,!1,!1,s)},
$S:z+13}
A.kyY.prototype={
$0(){return A.mXX(this.a)},
$S:0}
A.kAe.prototype={
$1(d){return d.lp()},
$S:z+0}
A.kCo.prototype={
$1(d){var x=this.a.a.c
new A.kB4(d).$1(x.c)
x.X()
return null},
$S:1}
A.kB4.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.kCp.prototype={
$1(d){var x,w=null,v=this.a,u=A.nFI(v),t=this.b,s=t.gj8(),r=v.a
if(s===0)t=new E.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new E.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(s).dI(t.gj8())+")"}u=D.kr(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),V.F2,!1,w,u)
t=v.a.c
s=t.e
r=B.b2(s?U.e7:Ay.rV,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,D.kr(B.d(s?new E.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.kB3(v))]
return Af.up(C.d.gai(x),w,w,8,C.d.gb8(x),12)},
$S:z+7}
A.kB3.prototype={
$0(){return this.a.a.c.pt()},
$S:0}
A.kCq.prototype={
$1(d){var x=this.a.a.c
new A.kB2().$1(x.c)
x.X()
return null},
$S:3}
A.kB2.prototype={
$1(d){return d.a=M.fu},
$S:z+0}
A.kCr.prototype={
$1(d){var x=this.a.a.c
new A.kB1(this.b).$1(x.c)
x.X()
return null},
$S:3}
A.kB1.prototype={
$1(d){return d.d=d.d.e3(B.ct([this.a],y.X))},
$S:z+0}
A.kCs.prototype={
$1(d){var x=this.a.a.c
new A.kB0(this.b).$1(x.c)
x.X()
return null},
$S:3}
A.kB0.prototype={
$1(d){return d.e=d.e.e3(B.ct([this.a],y.X))},
$S:z+0}
A.kCt.prototype={
$0(){return this.a},
$S:z+16}
A.kCu.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=(e.b-1080)/2,r=u.a
if(s>r)r=s
x=B.aM(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(D.aTg(B.d(new E.e(u.f.a.c.b.b).oP(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return B9.tC(0,t,C.n,t,C.u,t,I.h6,t,t,t,!1,t,C.y,!1,B.a([new G.DQ(new B.K(r,24,r,32+u.b.r.d),new Ba.S5(B.a([new Bi.ob(B.i(x,C.k,t,C.b,C.j,16,C.c),t),Bj.NC(new A.kB_(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+17}
A.kB_.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.bgL(e===0,e===x.length-1,A.nF9(this.b,w),new F.ax("task-slab-row-"+w.a,y.O))},
$S:z+18}
A.kui.prototype={
$1(d){return d.a===this.a.e},
$S:111}
A.kuj.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mR(v.a):x.dE(v)},
$S:0}
A.kuk.prototype={
$0(){var x=this.a,w=this.b
return A.bhC(x,w,new A.ku0(x,w,this.c))},
$S:0}
A.ku0.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.kul.prototype={
$0(){return A.mXN(this.a,this.b)},
$S:0}
A.ktn.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.ktp.prototype={
$1(d){return d.y},
$S:z+2}
A.ktq.prototype={
$0(){var x=this.a,w=this.b
return A.bhC(x,w,new A.ksZ(x,w,this.c))},
$S:0}
A.ksZ.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.ktr.prototype={
$0(){return A.e_L(this.a,this.b)},
$S:0}
A.kts.prototype={
$0(){return A.mXN(this.a,this.b)},
$S:0}
A.kuI.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.clG(AE.nA,null,e,null,w+(x===H.ao?"\u060c ":" \xb7 ")+this.b)},
$S:z+20}
A.kA1.prototype={
$0(){var x=this.a,w=x.a.c.pf(this.b),v=x.gfL(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
D.mbk(v,new E.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new E.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.kzS(x,w))},
$S:0}
A.kzS.prototype={
$0(){var x=this.a.a.c,w=x.a
w.po(this.b)
x.z=w.giV()
x.X()
return null},
$S:0}
A.kzy.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=F.a0(H.bn,0,y.P),w=J.P(x.a),x=x.b,v=new F.a1(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.w(x+s,w.gF()):B.M(B.X())
t.a=null
r=s.b
t.a=r
s=L.SK[C.q.a5(s.a,5)]
p.push(new D.EF(new B.O(E.b_(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.clH(Aw.Bq,s,q),q,q,new A.kzq(t,d),!1,q,q,q,!1,q,q,q))}return D.VF(p,q,q)},
$S:z+21}
A.kzq.prototype={
$0(){var x=this.a.a
B.aD(this.b,!1).aU(x.a)
return null},
$S:0}
A.kzz.prototype={
$0(){return this.a.a.c.oY(this.b,this.c)},
$S:0}
A.kyH.prototype={
$0(){return A.kvb(this.a)},
$S:8}
A.kxa.prototype={
$1(d){return new Ai.fg(new A.kwR(this.a,this.b),null)},
$S:z+22}
A.kwR.prototype={
$2(d,e){return B.i(B.a([new F.a6(new A.kwr(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:128}
A.kwr.prototype={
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
r=B.a([],y.d)
for(q=y.F,p=0;p<3;++p){o=M.jg[p]
n=new E.e(x.a.c.b.b)
r.push(new D.qQ(o,new B.O([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=D.aTh(r,u,new A.kw3(t,q),s,y.b3)
u=new E.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.a)
for(m=y.Y,p=0;p<3;++p){o=M.jk[p]
l=new E.e(x.a.c.b.b)
n.push(new D.qQ(o,new B.O([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=D.aTh(n,u,new A.kw4(t,q),r,y.B)
r=new E.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bn[p].a)
l=x.a.c
k=y.N
m=D.miE(j,j,l.gl3(),r,new A.kw5(t,q),m,j,t.c,k)
l=new E.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bX[p].a)
return G.bg(I.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,D.miE(j,j,x.a.c.gl2(),l,new A.kw7(t,q),n,j,t.d,k),j)],y.p),I.au,C.x,I.L,16,24,j)},
$S:z+5}
A.kw3.prototype={
$1(d){return this.b.$1(new A.kvx(this.a,d))},
$S:z+23}
A.kvx.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kw4.prototype={
$1(d){return this.b.$1(new A.kvw(this.a,d))},
$S:z+24}
A.kvw.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kw5.prototype={
$1(d){return this.b.$1(new A.kvv(this.a,d))},
$S:19}
A.kvv.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kw7.prototype={
$1(d){return this.b.$1(new A.kvu(this.a,d))},
$S:19}
A.kvu.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kx9.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.KN(new E.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.kwS(x,d)),new B.KN(new E.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.kwT(this.a,x,d))],y.J)},
$S:438}
A.kwS.prototype={
$0(){A.mXX(this.a)
this.b.$0()},
$S:0}
A.kwT.prototype={
$0(){var x=this.b.a.c
new A.kws(this.a).$1(x.c)
x.X()
this.c.$0()},
$S:0}
A.kws.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.lji.prototype={
$2(d,e){var x=null
return G.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.R(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+25}
A.lqQ.prototype={
$1(d){var x,w,v,u,t=null,s=this.a,r=s==null?t:s.$1(new A.lqo(d,this.c))
if(r==null)r=A4.Vj
s=B.a([this.b.$1(d)],y.p)
x=J.cM(r)
if(x.gfa(r)){w=x.gb8(r).b
s.push(D.J0(!1,B.d(x.gb8(r).a,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,w))}for(x=x.gBr(r),x=B.ft(x,1,t,x.$ti.l("cE.E")),w=x.$ti,x=new B.dm(x,x.gag(0),w.l("dm<cE.E>")),w=w.l("cE.E");x.B();){v=x.d
if(v==null)v=w.a(v)
u=v.b
s.push(new D.zp(new B.O(v.a,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,!1,!1,K.a0T,t))}return G.a5(B.i(s,C.k,t,C.b,C.f,24,C.c),C.n,t,C.u,t,t,t,t,t,t,!1,C.y)},
$S:z+26}
A.lqo.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lqR.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.lqm(d,r.e))
if(o==null)o=A4.Vj
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=G.a5(r.c.$1(d),C.n,q,C.u,q,q,q,q,q,q,!1,C.y)
w=B.a([],y.i)
for(v=J.j4(o),u=v.gBr(o),u=B.ft(u,1,q,u.$ti.l("cE.E")),t=u.$ti,u=new B.dm(u,u.gag(0),t.l("dm<cE.E>")),t=t.l("cE.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.AB(new B.O(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.AB(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.lqn(d),!1,!1))
if(v.gfa(o))w.push(new D.AB(B.d(v.gb8(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb8(o).b,!0,!1))
return D.boz(w,x,p)},
$S:z+1}
A.lqm.prototype={
$1(d){B.aD(this.a,!1).aU(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lqn.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kPm.prototype={
$1(d){var x=this.a.a.c
x.w=Ae.eS[d]
x.X()
return null},
$S:2}
A.kPn.prototype={
$0(){return new F.a6(new A.kP4(this.a,this.b,this.c),null)},
$S:z+6}
A.kP4.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(G.C(B.a([G.Q(i,1),new B.u(280,n,A.mYl(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.mYl(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=D.c4(m)
x=(m==null?$.c3():m).b
m=h.c
m.toString
m=D.c4(m)
if(m==null)m=$.c3()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=B4.vT(i)
i=h.c
i.toString
i=B.U(i,C.A)
i=i==null?n:i.gT()
t=(i==null?C.w:i).a7(1)
i=h.a.c.b.b
s=new E.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(i).gnq()
q=D.mCB(n,s,n,u.b,n,new E.e(i).pO(w,v),160*C.i.H(t,1,1.6),u.a,r)
p=B.i(B.a([B.d(new E.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.e.u(m.a.w),n,n,n,n,n),B.d(new E.e(h.a.c.b.b).b4(v),n,n,n,n,n,n,n,n,n,x.c,n,n,n,n,n),B.d(new E.e(h.a.c.b.b).ps(w,v),n,n,n,n,n,n,n,n,n,x.f,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.R(q,n,n),p],k))
else m.push(G.C(B.a([q,G.Q(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.nHo(h,h.a.c.Q))
i=A.kL7(h)
m.push(D.J0(!1,B.d(new E.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),Z.e3,n,i))
m=D.VA(B.i(m,C.k,n,C.b,C.j,12,C.c),n,n,n)
h=A.nGL(h,l)
m=l?G.C(B.a([G.Q(m,2),G.Q(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.i(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.nDd(h)
if(m==null){m=B.a([new A1.id(A.mWu(h),150,8,n),A.mWa(h)],k)
if(o!=null)m.push(o)
m.push(A.mVS(h,220))}else{i=B.aM(A.mWu(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A1.id(i,150,8,n),new A1.id(B.a([A.mWa(h),A.mVS(h,Math.max(220,m*7/12-57))],k),300,24,n)],k)}m=B.i(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.i(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.kK8.prototype={
$0(){return this.a.a.c.k9(-1)},
$S:0}
A.kK9.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=D.c4(p)
if(p==null)p=$.c3()
x=q.c
x.toString
x=D.c4(x)
if(x==null)x=$.c3()
w=p.b.e.u(x.a.r)
x=this.b
p=B.b9(r,r,r,r,r,r,r,r,r,w,x)
v=d.q(y.I).w
u=B.U(d,C.A)
u=u==null?r:u.gT()
t=B6.jU(r,p,v,u==null?C.w:u)
q=q.a.c
s=new E.e(q.b.b).pw(q.Q,!0)
return B.d(t<=e.b?x:C.z.k7(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,w,C.a1,r,r,r,r)},
$S:99}
A.kKa.prototype={
$0(){return this.a.a.c.k9(1)},
$S:0}
A.kJx.prototype={
$1(d){var x=this.a.a.c
x.cx.a1(0,this.b,d)
x.X()
return null},
$S:118}
A.kJv.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:88}
A.kPz.prototype={
$1(d){return new E.e(this.a.a.c.b.b).b4(C.i.a4(d*60))},
$S:4}
A.kLj.prototype={
$0(){return A.kKw(this.a)},
$S:8}
A.kKS.prototype={
$1(d){return new A.aNB(this.a.a.c,this.b)},
$S:z+28}
A.kKR.prototype={
$1(d){return B.a([new B.KN(new E.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.kKF(this.b,d))],y.J)},
$S:439}
A.kKF.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.oW(x.gcn())
if(x===!0)this.b.$1(!0)},
$S:0}
A.kLr.prototype={
$0(){return A.kOz(this.a)},
$S:8}
A.kP_.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.boz(B.a([new D.AB(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kOH(d),!1,!1),new D.AB(B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kOI(d),!0,!0)],y.i),x,v)},
$S:z+1}
A.kOH.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.kOI.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.kOm.prototype={
$1(d){return new B.n(AD.QA,d,null)},
$S:24}
A.kOf.prototype={
$1(d){var x=this.a
new A.kMi(x,d).$0()
x.X()
return null},
$S:z+44}
A.kMi.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kOg.prototype={
$1(d){var x=this.a
new A.kMh(x,d).$0()
x.X()
return null},
$S:9}
A.kMh.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.kOh.prototype={
$1(d){var x=this.a
new A.kMg(x,d).$0()
x.X()
return null},
$S:z+30}
A.kMg.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kOi.prototype={
$1(d){var x=this.a
new A.kMf(x,d).$0()
x.X()
return null},
$S:3}
A.kMf.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kOj.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).b4(C.i.a4(d*60))},
$S:z+31}
A.kMw.prototype={
$1(d){var x=this.a
new A.kMd(x,d).$0()
x.X()
return null},
$S:9}
A.kMd.prototype={
$0(){return this.a.e=C.i.a4(this.b*60)},
$S:0}
A.kMx.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?G.C(B.a([G.Q(B.i(B.a([v,u,t],s),C.k,w,C.b,C.j,24,C.c),2),G.Q(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.i(B.a([v,r,u,t],s),C.k,w,C.b,C.j,24,C.c)},
$S:44}
A.igf.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new E.e(p),n=q.gcn(),m=n.f?n.jB(o):C.dI,l=o.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),k=n.r?r:E.rk(n.a,n.b),j=B.T(2020,1,1,0,0,0,0),i=B.T(2040,12,31,0,0,0,0)
k=D.mCz($.dz(),m.v(0,"start"),j,r,l,i,n.gq1(),k)
i=o.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
l=n.c
j=C.q.cs(l,60)
l=C.q.a5(l,60)
x=m.v(0,"end")
w=o.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=n.d
v=B.a([],y.Z)
for(u=y.R,t=0;t<3;++t){s=H.bn[t]
v.push(new D.qQ(s.a,new B.O(E.b_(s.b,p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),u))}p=D.aTh(v,w,new A.ifW(q),n,y.N)
n=o.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
w=o.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.i(B.a([k,new A.cmb(new N.eN(j,l,0),new A.ifX(q),i,x,r),p,D.miO(r,m.v(0,"note"),w,n,5,2,new A.ifY(q))],y.p),C.k,r,C.b,C.f,16,C.c)},
$S:85}
A.ifX.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gcn()
new A.ifw(x,d).$0()
w.X()}},
$S:z+32}
A.ifw.prototype={
$0(){var x=this.b
return this.a.gcn().c=x.a*60+x.b},
$S:0}
A.ifW.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifx(x,d).$0()
w.X()
return null},
$S:1}
A.ifx.prototype={
$0(){return this.a.gcn().d=this.b},
$S:0}
A.ifY.prototype={
$1(d){var x=this.a,w=x.gcn()
new A.ifv(x,d).$0()
w.X()
return null},
$S:1}
A.ifv.prototype={
$0(){return this.a.gcn().e=this.b},
$S:0}
A.l3P.prototype={
$0(){return new F.a6(new A.l2T(this.a),null)},
$S:z+6}
A.l2T.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3=null,b4=B.U(b5,C.A)
b4=b4==null?b3:b4.gT()
x=(b4==null?C.w:b4).a7(1)
w=b6.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c\xa0":"\xa0\xb7\xa0"
b4=this.a
t=b4.a.c.go1()
s=new E.e(b4.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(D.xw(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.nIG(b4,t[o]))
p=b4.a.c.b.b
m=B.d(new E.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3)
p=n===0?b3:new E.e(p).oo(new B.aV(t,new A.l2g(),B.aO(t).l("aV<1>")).gag(0),t.length)
p=p==null?b3:B.d(p,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3)
q.push(D.xw(b3,!1,b3,AZ.RU,new A.l2h(b4),!1,b3,b3,b3,p,m,b3,b3,b3))
l=new A.TR(s,q,AY.jD)
k=b4.a.c.goq()
q=new E.e(b4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(D.xw(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=F.a0(k,0,y._),n=J.P(p.a),p=p.b,m=new F.a1(n,p),j=y.w,i=y.ch,h=y.O;m.B();){g=m.c
g=g>=0?new B.w(p+g,n.gF()):B.M(B.X())
f=g.a
e=g.b
g=b4.c.q(i)
g=g==null?b3:g.w.c
if(g==null)g=$.c3()
d=b4.c.q(i)
d=d==null?b3:d.w.c
if(d==null)d=$.c3()
d=d.a.dx.v(0,L.SK[C.q.a5(f,5)])
d.toString
d=D.ew(g.a,d,7)
g=b4.a.c.b.b
a0=e.a
a1=E.b_(a0[3],g)
g=new E.e(g).o0(e)
a2=b4.c
a2.toString
a2=B.a4(a2,C.A,j)
a2=a2==null?b3:a2.w
a2=a2==null?b3:a2.gT()
if((a2==null?C.w:a2).a7(1)>=1.5)a2="\n"
else a2=b4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new D.EF(new B.O(a1,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.O(g+a2+b4.a.c.ci(a0[4]),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.u(14,14,new D.fk(d,b3,C.B,b3),new F.ax("today-blocks-lead-"+f,h)),b3,b3,b3,!1,b3,b3,b3,!1,b3,b3,b3))}s.push(D.xw(b3,!1,b3,Aq.qF,new A.l2i(b4),!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
a3=new A.TR(q,s,A3.oy)
a4=b4.a.c.gn6()
s=new E.e(b4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a4.length===0)q.push(D.xw(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=a4.length,o=0;o<a4.length;a4.length===p||(0,B.H)(a4),++o){a5=a4[o]
n=b4.a.c.b.b
m=E.b_(a5.b,n)
n=new E.e(n).gcw()[B.b8(a5.f)-1]
i=b4.c
i.toString
i=B.a4(i,C.A,j)
i=i==null?b3:i.w
i=i==null?b3:i.gT()
if((i==null?C.w:i).a7(1)>=1.5)i="\n"
else i=b4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new D.EF(new B.O(m,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.O(n+i+b4.a.c.ci(a5.d),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.bZ(B0.pI,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,new F.ax("today-later-lead-"+a5.a,h)),b3,b3,new A.l2j(b4,a5),!1,b3,b3,b3,!1,b3,b3,b3))}a6=new A.TR(s,q,A3.oz)
s=new E.e(b4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(p=F.a0(H.bX,0,y.P),n=J.P(p.a),p=p.b,m=new F.a1(n,p);m.B();){j=m.c
j=j>=0?new B.w(p+j,n.gF()):B.M(B.X())
a7=j.b
i=a7.a
g=b4.a.c
d=g.b.b
a0=a7.b
a1=E.b_(a0,d)
j=L.SK[C.q.a5(j.a,5)]
d=E.b_(a0,d)
a8=g.jA(i)
A:{if(a8!=null){g=b4.a.c.b.b
g=E.b_(a8.b,g)
break A}g=new E.e(b4.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new D.EF(new B.O(d,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.O(g,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.a2(!0,new D.J_(a1,b3,36,j,b3,new F.ax("today-team-lead-"+i,h)),b3),b3,b3,b3,!1,b3,b3,b3,!1,b3,b3,b3))}a9=new A.TR(s,q,A3.nY)
s=b4.a.c.jG(H.ja)
b0=P.lz(new A.l2l(b4,u),b4.a.c.a.e.$0(),s,y.k)
s=new A.l3c()
b1=new F.cp(A.nJ9(b4),b4.w)
b2=new F.cp(A.nJs(b4),b4.y)
q=b4.a.c.b.b
p=$.dz()
n=new E.e(q).gcw()[B.b8(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new E.e(q).hP(p)
q=b4.c
q.toString
q=D.c4(q)
if(q==null)q=$.c3()
j=b4.c
j.toString
j=D.c4(j)
if(j==null)j=$.c3()
j=B.d(n+m+p,b3,b3,b3,b3,b3,b3,b3,b3,b3,q.b.e.u(j.a.Q),b3,b3,b3,b3,b3)
q=new E.e(b4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
p=b4.c
p.toString
p=D.c4(p)
if(p==null)p=$.c3()
n=b4.c
n.toString
n=D.c4(n)
if(n==null)n=$.c3()
n=B.a([B.i(B.a([j,B.J(b3,b3,b3,B.d(q,b3,b3,b3,b3,b3,b3,b3,b3,b3,p.b.b.u(n.a.r),b3,b3,b3,b3,b3),!1,b3,b3,b3,b3,b3,!1,b3,!1,b3,b3,!0,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,C.o,b3)],r),C.v,b3,C.b,C.j,4,C.c)],r)
if(v)C.d.D(n,B.a([T.lA(b3,B.a([new T.fo(b3,b3,B.a([b1,C.an,b2],r))],y.S),A2.nF,Q.dz,Q.fC),A.nIu(b4,l,a9,t.length!==0),G.C(B.a([G.Q(s.$1(B.a([a3,a6],r)),1),G.Q(b0,1)],r),C.v,b3,C.b,C.j,24,b3,b3)],r))
else C.d.D(n,B.a([b1,b2,B.jO(l,b4.x,b3,b3),a3,a9,b0,a6],r))
return s.$1(n)},
$S:10}
A.l2g.prototype={
$1(d){return d.y},
$S:z+2}
A.l2h.prototype={
$0(){return this.a.bJ(H.dg)},
$S:0}
A.l2i.prototype={
$0(){return this.a.bJ(H.fz)},
$S:0}
A.l2j.prototype={
$0(){return this.a.dE(this.b)},
$S:0}
A.l2l.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new E.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fd(j.a.c.z.a[0]))h.push(D.xw(k,!1,k,k,k,!1,k,k,k,k,B.d(new E.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=F.a0(j.a.c.z.a[0],0,y.n),w=J.P(x.a),x=x.b,v=new F.a1(w,x),u=y.O,t=this.b,s=e.b;v.B();){r=v.c
r=r>=0?new B.w(x+r,w.gF()):B.M(B.X())
q=r.b
p=q.a
switch(p[1].a){case 0:o=U.cM
break
case 1:o=AU.lc
break
case 2:o=Ar.ys
break
case 3:o=Bb.jS
break
default:o=k}n=j.a.c
n=new E.e(n.b.b).lv(q,n.d6(p[3]))
m=j.a.c.b.b
l=E.b_(p[4],m)
p=p[0]
s.toString
p=new E.e(m).pp(p,s)
h.push(new D.EF(new B.O(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.O(l+t+B.kp(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.bZ(o,k,k,k,k,k,k,k,k,k,k,k,k,new F.ax("today-feed-lead-"+r.a,u)),k,k,k,!1,k,k,k,!1,k,k,k))}return new A.TR(i,h,Bh.rf)},
$S:z+33}
A.l3c.prototype={
$1(d){return B.i(d,C.k,null,C.b,C.j,24,C.c)},
$S:71}
A.kWv.prototype={
$3$level(d,e,f){var x=f?Q.fC:Q.mR
return T.lA(null,B.a([new T.fo(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nF,Q.dz,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:196}
A.kYm.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.kYI.prototype={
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
return B.ae(D.cfG(new A.kZh(p,r,48*u,q,v.d,v.e,v.f),t,y.N),$async$$0)
case 2:s=e
if(r.c!=null&&s!=null){r=r.a.c
q=r.a
q.or(s)
r.z=q.giV()
r.X()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.kZh.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.AB(B.d(new E.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.kYU(d),!1,!1)],y.i),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.b8)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Ac.bY(E.b_(t.b,s.b.b),q,q,q,q,B.a([s.ci(t.d)],v),q,!0,t.a))}x=r.r
return D.boz(m,Ac.r4(!0,j,q,new A.kYV(n,r.f,x),new A.kYW(n),q,q,new A.kYX(l,n),new A.kYY(x,n),l*k,q,new A.kZ_(d),q,p),o)},
$S:z+1}
A.kYU.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.kZ_.prototype={
$1(d){var x=B.fC(d.x)
B.aD(this.a,!1).aU(x)
return null},
$S:z+34}
A.kYW.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bp1(e.a,!0,x,x,e.b,x,x,x,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,x,new A.kYL(e),Am.jf,!1,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,I.bf,x)},
$S:z+35}
A.kYL.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.kYV.prototype={
$1(d){var x=null
return new B.n(AO.aW,B.d(new E.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f.u(this.c.w),x,x,x,x,x),x)},
$S:27}
A.kYX.prototype={
$3(d,e,f){return new B.t(new B.E(0,1/0,this.a,1/0),new A.d63(e.a,f.k(0,C.t),f.k(0,C.C),this.b.a.c.b.b===H.ao,null),null)},
$S:z+36}
A.kYY.prototype={
$3(d,e,f){var x=null,w=this.b.c
w.toString
w=D.c4(w)
if(w==null)w=$.c3()
return B.i(B.a([e,new G.au(1,C.S,new D.fk(D.jZ(this.a,x,w.d.a.d),new B.n(B_.b4,f,x),C.B,x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:122}
A.kXS.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ad:d.e3(s.a)
x=new E.e(t).oH(s)
u=new E.e(u.a.c.b.b).ph(x)
t=w.e
t=w.d?t.Q:t.w
return new B.hV(B.J(v,v,v,Ad.cO(C.F,B.d(x,M.jE,v,v,v,v,v,v,v,v,w.c.a.wO(t,Y.a5,44,1.1),v,C.T,v,v,v),A9.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.kYn.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.b_(x.c.b,v)}else v=new E.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jC,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:316}
A.kYo.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.kYp.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=D.J0(!1,B.d(new E.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Av.F3,Ah.hQ,s.goV())
s=u.b.length===0
x=s?t:u.c
w=D.kr(B.d(new E.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.F_,!1,Ah.i8,x)
if(u.d)v=Af.up(q,t,t,8,w,12)
else{s=s?t:u.c
v=D.J0(!1,B.d(new E.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.EZ,t,s)}s=e.d<1/0?C.a9:C.S
return B.i(B.a([new G.au(1,s,u.e,t),v],y.p),C.k,t,C.cO,C.f,16,C.c)},
$S:16}
A.l_X.prototype={
$4(d,e,f,g){var x,w,v=null,u=this.a,t=u.dx,s=t.v(0,g)
s.toString
x=this.b.c
x.toString
x=D.c4(x)
s=D.ew(u,s,(x==null?$.c3():x).d.a.e)
x=this.c
w=t.v(0,g)
w.toString
w=B.d(e,v,v,v,v,v,v,v,v,v,x.r.u(u.j3(w)),v,v,v,v,v)
t=t.v(0,g)
t.toString
return new D.fk(s,new B.n(Ag.eI,B.J(v,v,v,B.i(B.a([w,Ad.cO(C.F,B.d(f,v,v,v,v,v,v,v,v,v,x.c.cN(u.j3(t),Y.a5),v,v,v,v,v),A9.aB)],y.p),C.k,v,C.cO,C.j,4,C.c),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,e+", "+f,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v),C.B,new F.ax("today-stat-"+d,y.O))},
$S:z+37}
A.l_S.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.U(d,C.A)
p=p==null?q:p.gT()
p=(p==null?C.w:p).a7(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).dI(w.gj9().length)
u=new E.e(x.a.c.b.b).b4(r.b)
w=x.a.c.b.b
t=new A.d6Q(new E.e(w),r.c,e.b/p<260,q)
p=r.d
s=y.p
s=B.a([T.lA(q,B.a([new T.fo(q,q,B.a([p.$4("tasks",new E.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,K.vL),C.an,p.$4("hours",new E.e(x.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,K.xM)],s))],y.S),L.dTJ,Q.dz,Q.fC)],s)
if(e.d<1/0)s.push(G.Q(t,1))
else{p=B.U(d,C.A)
p=p==null?q:p.gT()
s.push(new B.u(q,132*C.i.H((p==null?C.w:p).a7(1),1,1.5),t,q))}return B.i(s,C.k,q,C.b,C.j,16,C.c)},
$S:16}
A.kWO.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.hNe.prototype={
$2(d,e){return d>e?d:e},
$S:37}
A.i2a.prototype={
$2(d,e){var x,w=null,v=this.b,u=D.jZ(v,w,8),t=this.a,s=t.c
if(s<=0)v=Bf.eP
else{x=e.d
x=C.i.H(x*s,16,x)
v=D.ew(v,this.c,8)
v=new B.u(16,x,new D.fk(v.HK(t.d?w:0),w,C.B,w),w)}return new D.fk(u,new B.a7(AF.bj,w,w,v,w),C.B,w)},
$S:z+38}
A.lfo.prototype={
$1(d){return new D.a0q(d,null)},
$S:z+40}
A.lf8.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new E.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.boz(B.a([new D.AB(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.leN(d),!1,!1),new D.AB(B.d(new E.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.leO(d),!1,!0),new D.AB(B.d(new E.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.leQ(d),!0,!1)],y.i),u,v)},
$S:z+1}
A.leN.prototype={
$0(){B.aD(this.a,!1).aU(null)
return null},
$S:0}
A.leO.prototype={
$0(){B.aD(this.a,!1).aU(!1)
return null},
$S:0}
A.leQ.prototype={
$0(){B.aD(this.a,!1).aU(!0)
return null},
$S:0}
A.lg2.prototype={
$0(){return this.a.bJ(this.b)},
$S:0}
A.ldR.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="maya",g="Fieldwork Studio",f=this.a,e=f.a.c
if(!e.f){x=B.b2(A8.ay0,i,i,i,i,i,i,i,i,i,i,i,i,i)
e=e.b.b
w=B.d(new E.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.ahm(D.VA(D.ahr(B.a([D.J0(!1,B.d(new E.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,new A.ldx(f))],y.p),x,i,K.blN,w),i,i,i),i,!1,!0,i)}v=B.a4(d,C.af,y.w).w.a.a>=1024
e=B.a([],y.z)
for(x=F.a0(B.a([new B.w(f.w,O.aH),new B.w(f.x,O.bs),new B.w(f.y,O.bs),new B.w(f.z,O.aH)],y.aP),0,y.b),w=J.P(x.a),x=x.b,u=new F.a1(w,x);u.B();){t=u.c
t=t>=0?new B.w(x+t,w.gF()):B.M(B.X())
s=t.a
r=t.b
t=f.a.c.b.b
e.push(new D.a0r(r.a,new E.e(t).gku()[s].a,new E.e(t).gku()[s].b,r.b))}x=f.a.c
w=x.CW
u=B.a([],y.m)
for(q=0;q<4;++q){t=H.bN[q].a
p=A5.qT[t]
o=new E.e(f.a.c.b.b)
u.push(new D.VE(new B.bZ(p,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.O([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),o.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}t=f.a.c
p=t.r
o=t.as
if(v)n=new F.a6(new A.ldy(f),i)
else{n=new E.e(t.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
n=new D.VH(A.kL7(f),Z.e3,n,i,i,K.b0D,i)}t=t.d6(h)
m=B.d(f.a.c.d6(h),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=f.a.c
k=l.b.b
j=B.d(new E.e(k).j(g,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",g),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
m=D.VF(B.a([D.xw(i,!1,i,new D.J_(t,i,36,i,i,i),new A.ldz(f),!1,new E.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.d6(h),!1,i,j,m,i,i,i)],y.p),i,i)
switch(f.a.c.r.a){case 0:t=A.nJL(f)
break
case 1:t=A.nGg(f)
break
case 2:t=A.nHh(f)
break
case 3:t=A.nH5(f)
break
default:t=i}return D.mCT(new D.boO(t,u,p.a,new A.ldB(f),i,!1,new A.dVH(v,i),n,m,o==null,i),x.gq3(),w,e)},
$S:144}
A.ldx.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fm(H.bm)
return null},
$S:0}
A.ldB.prototype={
$1(d){return this.a.bJ(H.bN[d])},
$S:2}
A.ldy.prototype={
$2(d,e){var x,w,v,u=null,t="Add entry",s="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",r="Eintrag hinzuf\xfcgen",q=D.c4(d)
if(q==null)q=$.c3()
x=q.c.V(C.oL).gdi()
w=this.a
x=At.Gr(d,new E.e(w.a.c.b.b).j(t,s,"\u8a18\u9332\u3092\u8ffd\u52a0",r),q.b.e.zh(D.pr(C.ai),C.ai))+20+8<=e.b-x?Z.e3:u
v=A.kL7(w)
return D.J0(!1,B.d(new E.e(w.a.c.b.b).j(t,s,"\u8a18\u9332\u3092\u8ffd\u52a0",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x,u,v)},
$S:z+41}
A.ldz.prototype={
$0(){return this.a.bJ(H.qZ)},
$S:0}
A.k8M.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfZ().b,u=new A.k8N(w),t=new A.k8O(v),s=t.$1(C.ae),r=t.$1(C.H),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.H
break}return D.mCr(q,new A.k8J(w,v),r,!1,x,new B.lu(v.b.b,x,x),x,new A.k8K(u),new A.k8L(u),M.io,s,"Stint")},
$S:z+42}
A.k8N.prototype={
$1(d){var x=this.a
return new A.ca8(x.gfZ(),x.e)},
$S:7}
A.k8O.prototype={
$1(d){var x=this.a,w=D.nc_(x.r,x.f,d)
if(x.c)return w.lu(Bl.hA)
return w},
$S:z+43}
A.k8K.prototype={
$1(d){return B.a([A.mtU(this.a)],y.ci)},
$S:145}
A.k8L.prototype={
$1(d){return A.mtU(this.a)},
$S:93}
A.k8J.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a4(d,t,y.w).w,q=s.d
if(q==null){q=B.U(d,C.A)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c9(q)
q=r.pa(!0,q)
r=this.a
x=B.ay(y.c7,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cZ,!u,!1,!1,u,C.aO),new A.k8H(r))}return new P.hr(s,B.hq(Bk.FA(new AT.hu(x,e,t),new A.k8I(r)),q),t)},
$S:z+29}
A.k8I.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.ig()},
$S:0}
A.k8H.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hC()},
$S:0}
A.lrt.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function installTearOffs(){var x=a._instance_0u
x(A.bQg.prototype,"gik","cj",4)
var w
x(w=A.bj0.prototype,"giq","hC",3)
x(w,"giz","eK",4)
x(w,"glm","ig",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.j,[A.clH,A.cmb,A.clA,A.d76,A.bgL,A.TR,A.d6Q,A.dci,A.d63,A.dVH])
x(B.db,[A.eyS,A.eyP,A.i96,A.i97,A.iaK,A.iaL,A.iaM,A.i9z,A.i9A,A.iaN,A.iaO,A.iaP,A.iaR,A.iaU,A.iaV,A.hOQ,A.hOE,A.hOp,A.hOq,A.jF3,A.kEO,A.kEM,A.kEz,A.kDA,A.kDz,A.kDx,A.kDy,A.kAe,A.kCo,A.kB4,A.kCp,A.kCq,A.kB2,A.kCr,A.kB1,A.kCs,A.kB0,A.kui,A.ktn,A.ktp,A.kuI,A.kzy,A.kxa,A.kw3,A.kw4,A.kw5,A.kw7,A.kx9,A.kws,A.lqQ,A.lqo,A.lqR,A.lqm,A.kPm,A.kJx,A.kJv,A.kPz,A.kKS,A.kKR,A.kP_,A.kOm,A.kOf,A.kOg,A.kOh,A.kOi,A.kMw,A.ifX,A.ifW,A.ifY,A.l2g,A.l3c,A.kWv,A.kYm,A.kZh,A.kZ_,A.kYL,A.kYV,A.kYX,A.kYY,A.kXS,A.kYn,A.l_X,A.lfo,A.lf8,A.ldB,A.k8N,A.k8O,A.k8K,A.k8L,A.lrt])
x(B.dX,[A.eyQ,A.eyR,A.ewh,A.i8B,A.i8C,A.idy,A.idd,A.iaX,A.iaW,A.hOF,A.kEm,A.kE_,A.kDv,A.kCU,A.kCu,A.kB_,A.kwR,A.kwr,A.lji,A.kP4,A.kK9,A.kOj,A.kMx,A.igf,A.l2T,A.l2l,A.kYW,A.kYo,A.kYp,A.l_S,A.hNe,A.i2a,A.ldR,A.ldy,A.k8M,A.k8J])
x(B.k,[A.bQ0,A.aNB,A.bHy,A.ca8])
x(B.m,[A.bQg,A.bQH,A.bj0,A.dVv])
x(B.dR,[A.iaQ,A.iaT,A.hOL,A.hOD,A.hO7,A.hO5,A.hO6,A.kyY,A.kB3,A.kCt,A.kuj,A.kuk,A.ku0,A.kul,A.ktq,A.ksZ,A.ktr,A.kts,A.kA1,A.kzS,A.kzq,A.kzz,A.kyH,A.kvx,A.kvw,A.kvv,A.kvu,A.kwS,A.kwT,A.lqn,A.kPn,A.kK8,A.kKa,A.kLj,A.kKF,A.kLr,A.kOH,A.kOI,A.kMi,A.kMh,A.kMg,A.kMf,A.kMd,A.ifw,A.ifx,A.ifv,A.l3P,A.l2h,A.l2i,A.l2j,A.kYI,A.kYU,A.kWO,A.leN,A.leO,A.leQ,A.lg2,A.ldx,A.ldz,A.k8I,A.k8H])
w(A.cX6,B.nn)})()
B.cy(b.typeUniverse,JSON.parse('{"clH":{"j":[],"b":[]},"cmb":{"j":[],"b":[]},"clA":{"j":[],"b":[]},"bQ0":{"k":[],"b":[]},"bgL":{"j":[],"b":[]},"aNB":{"k":[],"b":[]},"bQH":{"m":["aNB"]},"TR":{"j":[],"b":[]},"bj0":{"m":["ca8"]},"bHy":{"k":[],"b":[]},"ca8":{"k":[],"b":[]},"bQg":{"m":["bQ0"]},"d76":{"j":[],"b":[]},"cX6":{"Z":[]},"d6Q":{"j":[],"b":[]},"dci":{"j":[],"b":[]},"d63":{"j":[],"b":[]},"dVH":{"j":[],"b":[]},"dVv":{"m":["bHy"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eR"),D:x("D2<ep>"),x:x("D2<z>"),j:x("qQ<eR>"),E:x("qQ<ek>"),R:x("qQ<l>"),Y:x("qQ<en>"),F:x("qQ<eo>"),A:x("qQ<r>"),k:x("aX"),I:x("e3"),U:x("o<J1>"),u:x("o<LC>"),m:x("o<VE>"),i:x("o<AB>"),V:x("o<zq>"),T:x("o<D2<ep>>"),f:x("o<D2<z>>"),G:x("o<qQ<eR>>"),Q:x("o<qQ<ek>>"),Z:x("o<qQ<l>>"),a:x("o<qQ<en>>"),d:x("o<qQ<eo>>"),K:x("o<qQ<r>>"),g:x("o<Pp>"),o:x("o<LF>"),z:x("o<a0r>"),bT:x("o<f>"),am:x("o<fx>"),e:x("o<cR>"),c:x("o<dr>"),b8:x("o<bY>"),aP:x("o<+(dP<m<k>>,jw)>"),J:x("o<+label,run(l,~())>"),ci:x("o<d5<@>>"),s:x("o<l>"),S:x("o<fo>"),p:x("o<b>"),L:x("o<b7?>"),r:x("ak<fh>"),cl:x("ak<m<k>>"),c1:x("ak<bQH>"),t:x("ak<bj0>"),w:x("eU"),W:x("ep"),aX:x("eN"),b:x("+(dP<m<k>>,jw)"),P:x("+id,name(l,+(l,l,l,l))"),n:x("+at,kind,minutes,person,subject(aX,p8,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),c7:x("fZ"),aa:x("ek"),N:x("l"),B:x("en"),b3:x("eo"),v:x("lP<l>"),O:x("ax<l>"),cb:x("ax<l?>"),l:x("b"),C:x("V"),cE:x("aK<f?>"),aY:x("aK<aC?>"),ch:x("aNZ"),y:x("z"),bk:x("r"),q:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
L.bl9=new D.Pk(64,20,null)
L.SK=x([K.Au,K.vL,K.xM,K.Av,K.vM],B.L("o<vo>"))
L.cmo=new AW.zB(12)
L.dTJ=new B.cm([1,L.cmo],B.L("cm<x,pm>"))
L.blD=new D.ahp(null,24,null)
L.e83=new B.n(A6.Jf,L.blD,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"ojW","nhb",()=>{var w,v,u,t,s=B.a([],B.L("o<oF>"))
for(w=$.mzs(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.x0(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["c5bl1O0cgy7FmZ6kKOy2ZULSELk="]=a.current})($__dart_deferred_initializers__);