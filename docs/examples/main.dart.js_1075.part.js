((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,Aq,Ar,As,Y,At,A={cyx:function cyx(d,e,f){this.c=d
this.d=e
this.a=f},cz1:function cz1(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.x=g
_.a=h},eTJ:function eTJ(d){this.a=d},eTG:function eTG(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},eTH:function eTH(d,e,f){this.a=d
this.b=e
this.c=f},eTI:function eTI(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},cyq:function cyq(d,e){this.f=d
this.a=e},eR8:function eR8(){},
nPp(d){var x,w,v,u,t,s=null,r=T.wf(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).aY(q)
w=new E.e(d.a.c.b.b).mK(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).aY(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=O.dS
break A}t=O.eS
break A}r=A.n9i(u,v?s:new E.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).aY(o)
u=new E.e(d.a.c.b.b).mK(o)
return B.a([r,A.n9i(s,s,new E.e(d.a.c.b.b).q0(n),w,s,x,u)],y.g)},
oxV(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pk(x.gpB(),t)
x=A.n9i(u,u,new E.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nP4(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=T.wd(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).glb()
s=T.we(s)
return B.h(B.a([D.b_8(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),D.XN(new D.bxk(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nOL(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new E.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=D.c9(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c8():m).b.f,w,w,w,w,w))}else{o=new E.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=D.c9(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c8():m).b.f,w,w,w,w,w)
n=d.a.c
m=new E.e(n.b.b).j(v,u,t,s)
n=T.wb(n)
x=d.a.c
C.d.D(p,B.a([o,new D.bxA(n,m,new A.kgB(d),new E.e(x.b.b).glb(),T.wc(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([D.b_8(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),D.XN(p,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
oBg(d){var x=null
return B4.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.lmD(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lmE(d),y.H)},
oAR(d){return new A.lfO(d)},
nQY(d){var x
d.e.fJ(I.dr)
x=d.a.c
new A.lhg().$1(x.c)
x.W()},
oB2(d){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gjo(),j=J.hf(d.a.c.z.a[3])&&l.gng()
m=d.a.c
x=m.b.b
w=B.d(new E.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=y.p
u=D.b_f(B.a([D.G1(Al.v9,n,m.gdV(),n,new E.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giB()],v),n,w)
w=d.a.c.b.b
w=B.a([D.nuB(d.e,new E.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.ljS(d),new E.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aI(new A.ljT(d,l),n)],v)
if(l.giZ()>0){m=B.a([],v)
x=l.a
if(x!==M.fn)m.push(D.nul(B.d(new E.e(d.a.c.b.b).tq(x),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.ljU(d),!0))
for(x=l.d,x=x.gaN(x);x.B();){t=x.gF()
m.push(new D.al1(new B.N(d.a.c.c7(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.ljV(d,t),n))}for(x=l.e,x=x.gaN(x);x.B();){t=x.gF()
m.push(new D.al1(new B.N(d.a.c.cZ(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.ljW(d,t),n))}w.push(Ak.hX(m,I.av,C.w,8,8))}if(d.a.c.e)w.push(A.ozL(d))
m=B.b6(j?Az.zi:V.FX,n,n,n,n,n,n,n,n,n,n,n,n,n)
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
if(j){s=A.oAR(d)
v.push(D.la(B.d(new E.e(d.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,s))}q=D.XN(D.alc(v,m,x,K.Ev,t),n,n,n)
m=d.a.c
if(m.y!==M.eq){x=B.aL(w,y.l)
x.push(d.jR(new A.ljY(q)))
return D.n9g(A.al7(B.h(x,C.k,n,C.b,C.j,16,C.c),n,!1,!0,u),m.gdV())}m=d.c
m.toString
p=B.a2(m,n,y.w).w
m=p.a.a
if(m>=1024)o=32
else o=m>=600?24:16
m=d.a.c
return D.n9g(A.al7(new F.a5(new A.ljZ(o,p,w,k,q,d),n),n,!0,!1,u),m.gdV())},
ozL(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nQt(d,W.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.eTn(B.d(new E.e(m.b.b).or(W.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.Ew),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=G.bd(I.L,B.a([m,D.G1(Ap.v8,p,x.goq(),p,new E.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.ax,C.w,I.L,8,8,p)
m=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.U)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new W.lD(q,u).gag(0)===0?p:s.b
v.push(new D.Kt(s.a,r,s.c,p))}return G.bd(I.eU,B.a([x,D.n97(!0,v,m)],w),I.ax,C.w,I.L,8,8,p)},
ozY(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.cu([r],q),o=d.a.c
if(o.e)x=W.fI(o.d,q).a.k(0,r)
else{q=o.as
x=(q==null?s:q.b.a)===r}q=d.a.c
q=q.e?new B.a6(!0,new D.XO(x,C.n,!1,s,s),s):new B.a6(!0,new D.Kr(q.cZ(e.e),s,36,L.UE[C.q.a5(C.d.ei(H.bS,new A.lag(e)),5)],s,s),s)
o=d.a.c
w=B.d(E.aW(e.b,o.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=o.c7(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(o+u+new E.e(v).hK(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=d.a.c
u=o.e?x:s
t=D.ym(u,!1,s,q,new A.lah(d,e),x,s,!1,s,v,w,s,s,s)
q=o.b.b
q=B.a([new D.No(B.d(e.y?new E.e(q).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new E.e(q).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),new A.lai(d,p,e),B.b6(R.cW,s,s,s,s,s,s,s,s,s,s,s,s,s),!1),new D.No(B.d(new E.e(q).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),new A.laj(d,p),B.b6(Aj.nk,s,s,s,s,s,s,s,s,s,s,s,s,s),!0)],y.o)
q=B.a([G.R(D.nuD(B.J(s,s,s,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,x,s,s,s,s,s,s,s,s,C.o,s),q),1)],y.p)
if(!d.a.c.e)q.push(new B.n(As.os,A.oA8(d,p,r),s))
return G.D(q,C.h,s,C.b,C.j,0,s,s)},
nQt(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.n8(d.a.c.z.a[3],new A.l9a(e)).cK(0,new A.l9c()),r=d.a
if(s){x=r.c
w=new E.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new E.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b6(s?Ax.L5:R.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new D.Au(x,new A.l9d(d,e,s),u,!1),new D.Au(B.d(new E.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l9e(d,e),B.b6(Be.v5,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new D.Au(B.d(new E.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l9f(d,e),B.b6(Aj.nk,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.V)},
oA8(d,e,f){var x=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.nuv(!0,new A.laF(d,f),A.nQt(d,e),x)},
bq6(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq6=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$bq6)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq6,w)},
nQM(d,e){return A.bq6(d,e,new A.lh1(d,e))},
ejJ(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejJ=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.nl9(null,new A.lgt(d),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejJ)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq6(d,e,new A.lgu(d,e,u)),$async$ejJ)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejJ,w)},
lbm(d){return A.oAj(d)},
oAj(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lbm=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.nl9(new A.ldU(u,d),new A.ldV(u,d),new E.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new E.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lbm)
case 2:return B.ap(null,w)}})
return B.aq($async$lbm,w)},
oAA(d){return new A.lfu(d)},
oHd(d){return new F.a5(new A.m4C(d),null)},
nl9(d,e,f,g,h,i){if(B.a2(g,C.aa,y.w).w.a.a<600)return D.noq(new A.mcH(d,e,i),g,null,h,i)
return D.csq(new A.mcI(d,h,e,f,i),g,i)},
oCf(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=Ae.eL[x]
v=new E.e(d.a.c.b.b)
q.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.n9k(new A.lyy(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.b_f(B.a([d.giB()],r),t,q)
r=d.c
r.toString
r=B.a2(r,C.aa,y.w).w
return A.al7(A.niP(d,d.jR(new A.lyz(u,d,s))),t,r.a.a>=1024,!0,q)},
nRr(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qj(w.Q)
w=d.a.c.b.b
return G.D(B.a([D.G1(AB.G1,x,new A.lst(d),x,new E.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),G.R(B.J(x,x,x,new B.a6(!0,new F.a5(new A.lsu(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.G1(AC.TM,x,new A.lsv(d),x,new E.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
oBE(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
a4.toString
a4=D.c9(a4)
if(a4==null)a4=$.c8()
x=a5.a.c
w=x.Q
v=x.mp(w)
x=a5.c
x.toString
x=B.S(x,C.z)
x=x==null?a3:x.gR()
u=(x==null?C.x:x).a_(1)>=1.6
if(v.length===0)return D.XN(D.alc(C.aD,AH.tA,a3,K.Ev,B.d(new E.e(a5.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)),a3,a3,a3)
x=a5.a.c.pv(w,a6)
t=y.p
s=B.a([],t)
for(r=a5.a.c.nl(w),q=r.length,p=y.am,a4=a4.a.w,o=0;o<r.length;r.length===q||(0,B.H)(r),++o){n=r[o]
m=new E.e(a5.a.c.b.b).nk(n)
if(u)l="\n"
else l=a5.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).aY(k.hp(w)[B.b5(n)-1])
l=B.a([new B.bQ(l+k,a3,a3,C.a2,a3,a3,a3,a3,a3,a3,new B.aD(!0,a4,a3,a3,a3,a3,a3,C.aF,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],t)
for(j=C.d.gaN(v),i=new B.mb(j,new A.lrJ(n));i.B();){h=j.gF()
g=a5.a.c.b.b
f=h.a
e=E.aW(f[3],g)
g=new E.e(g).fN(f[5])
d=new E.e(a5.a.c.b.b).fN(f[1])
a0=a5.a.c
a1=a0.b.b===H.ao?"\u060c ":" \xb7 "
a0=a0.c7(f[4])
a2=u?"\n"+new E.e(a5.a.c.b.b).aY(f[1]-f[5]):""
f=u?a3:new B.N(new E.e(a5.a.c.b.b).aY(f[1]-f[5]),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)
k.push(new D.Ef(new B.N(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.N(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,f,a3,a3,!1,a3,a3,a3,!1,a3,a3,a3))}s.push(new D.XS(new B.N(a3,new B.bQ(m,l,a3,C.a2,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.h(k,C.k,a3,C.b,C.j,0,C.c),a3,a3,n,a3))}return D.nug(s,x,Bg.dF,!0,new A.lrK(a5,w),y.k)},
oCx(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.aw(a0),B.aG(a0)+x,0,0,0,0)
w=d.a.c.hp(a0)
v=y.s
u=B.a([],v)
for(f=F.a_(e,0,f),t=J.P(f.a),f=f.b,s=new F.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.Y())
q=d.a.c.b.b
u.push(new E.e(q).gcs()[B.b5(r.b)-1]+" "+new E.e(q).aY(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gR()
f=(f==null?C.x:f).a_(12)
t=d.a.c.b.b
s=new E.e(t).j(j,i,h,g)
t=C.d.aD(u,new E.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.ce[B.b5(o)-1]:new E.e(u).gcs()[B.b5(o)-1])}u=new E.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=F.a_(w,0,y.q),n=J.P(q.a),q=q.b,m=new F.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Y())
r.push(new N.cG(l.a,l.b/60))}u=B.a([new N.dd(u,r)],y.c)
r=new E.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,D.nui(v,new A.lyN(d),180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lsK(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lsK=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.nl9(new A.ltk(d,u),new A.ltl(d,u),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lsK)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.n1c(t,new E.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$lsK,w)},
lty(d){return new A.ltH(d)},
oBW(d){return new A.lu_(d)},
lxz(d){var x=0,w=B.ar(y.H),v
var $async$lxz=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(D.csq(new A.ly5(d),v,y.y),$async$lxz)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fc(H.bj)}return B.ap(null,w)}})
return B.aq($async$lxz,w)},
oC1(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.lxk(),a7=B.d(new E.e(a5.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=a4.cZ("maya")
x=B.d(a8.a.c.cZ("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.ym(g,!1,g,new D.Kr(a4,g,36,g,g,g),g,!1,g,g,g,B.d(new E.e(w).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g,g)
w=B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.XT(B.a([x,D.ym(g,!0,g,B6.G5,A.oBW(a8),!1,g,!1,g,g,w,g,g,g)],a4),g,a7)
a7=a8.a.c.b.b
w=B.d(new E.e(a7).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a7=new E.e(a7).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.G)
for(t=y.j,s=0;s<3;++s){r=M.ix[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.ru(r,new B.N([q.j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.b_9(u,a7,new A.lvo(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.A
x=B.a([new D.ru(0,B.d(new E.e(x).j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.K)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.dL(C.i.a3(o*100))
l=m+"%"
x.push(new D.ru(o,new B.N(n.j(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.b_9(x,u,new A.lvp(a5),t,y.bk))
u=new E.e(a8.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.Q)
for(p=y.E,s=0;s<4;++s){k=H.i9[s]
q.push(new D.ru(k,new B.N(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.b_9(q,u,new A.lvq(a5),t,y.aa))
t=a8.a.c.b.b
q=D.cyp(B.d(new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),!0)
p=a5.c
n=new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.x
j=D.XT(B.a([a7,x,u,a6.$1(B.h(B.a([q,D.n9h(!0,new A.lvr(a5),B.a([new D.Eg(!1,B.d(new E.e(t).j(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.Eg(!0,B.d(new E.e(t).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.f),p,n,y.y)],a4),C.k,g,C.b,C.j,8,C.c))],a4),20,w)
w=a8.a.c.b.b
n=B.d(new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=a5.e
i=D.XT(B.a([a6.$1(D.nuA(new A.lvs(a8),5,60,5,new A.lvt(a5),new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n)
n=a8.a.c.b.b
p=B.d(new E.e(n).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=D.XT(B.a([D.ym(g,!1,g,AJ.xb,g,!1,g,g,g,g,B.d(new E.e(n).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g,g)],a4),g,p)
p=B.d(new E.e(a8.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.b_f(B.a([a8.giB()],a4),g,p)
a4=a8.c
a4.toString
a4=B.a2(a4,C.aa,y.w).w
return A.al7(A.niP(a8,new F.a5(new A.lvu(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
nS5(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.x:x).a_(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
oF3(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.b_f(B.a([D.G1(Bd.C8,x,d.gip(),x,new E.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new F.cp(d.giB(),d.z)],y.p),x,v)
w=d.c
w.toString
w=B.a2(w,C.aa,y.w).w
return A.al7(A.niP(d,d.jR(new A.lOM(d))),x,w.a.a>=1024,!0,v)},
niP(d,e){var x,w,v,u=null,t=d.c
t.toString
x=y.w
if(!(B.a2(t,C.aa,x).w.a.a>=1024))return e
t=d.c
t.toString
w=B.a2(t,u,x).w
x=w.a.a
if(x>=1024)v=32
else v=x>=600?24:16
return new B.a7(C.N,u,1,new B.t(new B.C(0,1136+2*v,0,1/0),new B.n(new B.K(v,24,v,32+w.r.d),e,u),u),u)},
oDD(d,e,f,g){var x,w=null,v=new A.lFQ(),u=v.$2(D.b_8(B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),D.b_8(B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w)),t=d.c
t.toString
t=B.iy(e.aIf(t),d.x,w,w)
x=d.c
x.toString
return B.h(B.a([u,v.$3$level(t,f.aIf(x),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oEe(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=d.a.c,i=j.z.a[4],h=j.jk("maya")
j=i==null
x=!j&&h!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lHU(i),v),v.l("b7.E"))
w=d.c
w.toString
w=D.c9(w)
t=(w==null?$.c8():w).a
w=d.c
w.toString
w=D.c9(w)
s=(w==null?$.c8():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?k:w.gR()
q=(w==null?C.x:w).a_(1)
w=new A.lHi(d,i,s,x,t)
v=d.c
v.toString
v=D.c9(v)
v=D.eN(t,k,(v==null?$.c8():v).d.a.e)
p=d.a.c.b.b===H.ao?1:1.5
o=C.i.G(q,1,1.35)
p=B.eE(B.b8(D.j2(k,x?D.eN(t,t.y,8):D.kw(t,k,8)),12*o,AT.nz),new B.p(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.Q:t.w
m=y.p
n=G.D(B.a([p,new G.at(1,C.R,B.d(o,AU.m9,k,k,k,k,k,k,k,k,s.e.u(n),k,k,k,k,k),k)],m),C.h,k,C.b,C.j,8,k,k)
p=h==null?k:h.a
o=t.w
l=d.c
l.toString
l=N.bS(l)!==O.ab?C.ac:AP.ir
p=B.a([n,N.fn(new A.lHV(x,d,h,s),k,C.dt,l,new F.ay(p,y.cb),k,new B.k4(o,t.r),y.d1)],m)
if(x)p.push(B.d(d.a.c.c7(h.d)+A.nS5(d)+new E.e(d.a.c.b.b).os(i.a),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))
else{if(r!=null){n=r.a
n=n[1]===H.ld&&n[3]==="maya"}else n=!1
if(n){n=d.a.c
p.push(B.d(new E.e(n.b.b).l5(r,n.cZ(r.a[3])),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))}p=B.h(p,C.k,k,C.b,C.j,4,C.c)
o=d.a
if(j)j=w.$1(o.c.a.e.$0())
else{j=o.c.jv(C.eJ)
j=P.ll(new A.lHW(w),d.a.c.a.e.$0(),j,y.k)}return new F.a5(new A.lHX(d,u,new A.lIh(x,d,q,u,s,t),x,new D.fE(v,new B.n(A6.Kw,B.h(B.a([p,j],m),C.k,k,C.cU,C.j,8,C.c),k),C.C,AR.lc)),M.iN)},
oEK(d){var x,w=$.dp(),v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0),u=d.a.c.jc(v),t=d.a.c.hp(v)
w=d.c
w.toString
w=D.c9(w)
if(w==null)w=$.c8()
x=d.c
x.toString
x=D.c9(x)
if(x==null)x=$.c8()
return new F.a5(new A.lKB(d,u,t,new A.lKP(w.a,d,x.b)),null)},
oDR(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=d.a.c,m=n.z.a[4]
m=m==null?o:m.b
x=e.a
w=m===x
v=n.c7(e.d)
u=w?v+A.nS5(d)+new E.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
n=d.c
n.toString
n=D.c9(n)
t=(n==null?$.c8():n).a
n=y.O
m=d.a.c.b.b
s=e.b
r=B.d(E.aW(s,m),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=B.d(u,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=e.y
m=E.aW(s,m)
if(p)s=An.eq(o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,Ao.aS,o,new B.aJ(B.dk(o,o,t.w,o,C.kj,o,o,o,o,o,o,o,o,o,o,o,o,!0,o,o,o,o,o,o,o,o),y.aY))
else s=w?An.eq(o,o,o,o,o,o,o,o,new B.aJ(t.Q,y.cE),o,o,o,o,o,o,o,o,o,o,o,o,Ao.aS,o,o):o
return D.ym(p,!1,new F.ay("plan-"+x,n),new B.a6(!0,new D.XO(p,C.n,!1,o,new F.ay("today-plan-lead-"+x,n)),o),new A.lGc(d,e),!1,m+", "+u,!1,s,q,r,o,o,o)},
mZI(d){var x=0,w=B.ar(y.l),v
var $async$mZI=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(D.o0r(),$async$mZI)
case 3:v=new A.bRq(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZI,w)},
nlo(d){return AK.zH(new A.mdm(d),C.ac,null,C.ac,y.H)},
c_W:function c_W(d,e,f){this.c=d
this.d=e
this.a=f},
c0d:function c0d(){var _=this
_.e=_.d=$
_.c=_.a=null},
iFd:function iFd(d){this.a=d},
iFe:function iFe(d){this.a=d},
iFM:function iFM(d){this.a=d},
iFN:function iFN(d){this.a=d},
iKN:function iKN(d,e){this.a=d
this.b=e},
iKq:function iKq(d,e,f){this.a=d
this.b=e
this.c=f},
iIa:function iIa(d){this.a=d},
iHX:function iHX(d){this.a=d},
iHY:function iHY(d,e){this.a=d
this.b=e},
iI_:function iI_(d,e){this.a=d
this.b=e},
iI8:function iI8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iGk:function iGk(d,e){this.a=d
this.b=e},
iGl:function iGl(d,e){this.a=d
this.b=e},
iI0:function iI0(d,e){this.a=d
this.b=e},
iI1:function iI1(d,e){this.a=d
this.b=e},
iI2:function iI2(d,e){this.a=d
this.b=e},
iI3:function iI3(d,e){this.a=d
this.b=e},
iI4:function iI4(d,e){this.a=d
this.b=e},
iI5:function iI5(d,e){this.a=d
this.b=e},
iI6:function iI6(d,e){this.a=d
this.b=e},
iI7:function iI7(d){this.a=d},
dmp:function dmp(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
iiZ:function iiZ(d,e){this.a=d
this.b=e},
ij3:function ij3(d,e){this.a=d
this.b=e},
iiT:function iiT(d,e){this.a=d
this.b=e},
iiS:function iiS(d,e){this.a=d
this.b=e},
iiR:function iiR(d,e){this.a=d
this.b=e},
iiD:function iiD(d,e){this.a=d
this.b=e},
iil:function iil(d,e){this.a=d
this.b=e},
iiE:function iiE(d,e,f){this.a=d
this.b=e
this.c=f},
iij:function iij(d){this.a=d},
iik:function iik(d,e){this.a=d
this.b=e},
kgB:function kgB(d){this.a=d},
lmE:function lmE(d){this.a=d},
lmD:function lmD(d){this.a=d},
lmb:function lmb(d){this.a=d},
llX:function llX(d){this.a=d},
llI:function llI(d){this.a=d},
llh:function llh(d){this.a=d},
llg:function llg(d,e){this.a=d
this.b=e},
lle:function lle(){},
llc:function llc(d,e){this.a=d
this.b=e},
lks:function lks(d,e){this.a=d
this.b=e},
llf:function llf(d){this.a=d},
lfO:function lfO(d){this.a=d},
lhg:function lhg(){},
ljS:function ljS(d){this.a=d},
lil:function lil(d){this.a=d},
ljT:function ljT(d,e){this.a=d
this.b=e},
lij:function lij(d){this.a=d},
ljU:function ljU(d){this.a=d},
lii:function lii(){},
ljV:function ljV(d,e){this.a=d
this.b=e},
lih:function lih(d){this.a=d},
ljW:function ljW(d,e){this.a=d
this.b=e},
lig:function lig(d){this.a=d},
ljY:function ljY(d){this.a=d},
ljZ:function ljZ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lif:function lif(d,e){this.a=d
this.b=e},
lag:function lag(d){this.a=d},
lah:function lah(d,e){this.a=d
this.b=e},
lai:function lai(d,e,f){this.a=d
this.b=e
this.c=f},
l9Q:function l9Q(d,e,f){this.a=d
this.b=e
this.c=f},
laj:function laj(d,e){this.a=d
this.b=e},
l9a:function l9a(d){this.a=d},
l9c:function l9c(){},
l9d:function l9d(d,e,f){this.a=d
this.b=e
this.c=f},
l8M:function l8M(d,e,f){this.a=d
this.b=e
this.c=f},
l9e:function l9e(d,e){this.a=d
this.b=e},
l9f:function l9f(d,e){this.a=d
this.b=e},
laF:function laF(d,e){this.a=d
this.b=e},
lh1:function lh1(d,e){this.a=d
this.b=e},
lgQ:function lgQ(d,e){this.a=d
this.b=e},
lgt:function lgt(d){this.a=d},
lgh:function lgh(d,e){this.a=d
this.b=e},
lgu:function lgu(d,e,f){this.a=d
this.b=e
this.c=f},
lfu:function lfu(d){this.a=d},
ldV:function ldV(d,e){this.a=d
this.b=e},
ldx:function ldx(d,e){this.a=d
this.b=e},
ld3:function ld3(d,e,f){this.a=d
this.b=e
this.c=f},
lcr:function lcr(d,e){this.a=d
this.b=e},
lbI:function lbI(d,e){this.a=d
this.b=e},
lct:function lct(d,e){this.a=d
this.b=e},
lbH:function lbH(d,e){this.a=d
this.b=e},
lcu:function lcu(d,e){this.a=d
this.b=e},
lbG:function lbG(d,e){this.a=d
this.b=e},
lcv:function lcv(d,e){this.a=d
this.b=e},
lbF:function lbF(d,e){this.a=d
this.b=e},
ldU:function ldU(d,e){this.a=d
this.b=e},
ldy:function ldy(d,e){this.a=d
this.b=e},
ldz:function ldz(d,e,f){this.a=d
this.b=e
this.c=f},
ld4:function ld4(d){this.a=d},
m4C:function m4C(d){this.a=d},
bpb:function bpb(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
dat:function dat(d,e,f,g){var _=this
_.b=d
_.c=e
_.d=f
_.a=g},
mcH:function mcH(d,e,f){this.a=d
this.b=e
this.c=f},
mcc:function mcc(d,e){this.a=d
this.b=e},
mcI:function mcI(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mca:function mca(d,e){this.a=d
this.b=e},
mcb:function mcb(d){this.a=d},
lyy:function lyy(d){this.a=d},
lyz:function lyz(d,e,f){this.a=d
this.b=e
this.c=f},
lye:function lye(d,e,f){this.a=d
this.b=e
this.c=f},
lst:function lst(d){this.a=d},
lsu:function lsu(d,e){this.a=d
this.b=e},
lsv:function lsv(d){this.a=d},
lrK:function lrK(d,e){this.a=d
this.b=e},
lrJ:function lrJ(d){this.a=d},
lyN:function lyN(d){this.a=d},
ltH:function ltH(d){this.a=d},
ltl:function ltl(d,e){this.a=d
this.b=e},
ltk:function ltk(d,e){this.a=d
this.b=e},
lt4:function lt4(d,e){this.a=d
this.b=e},
lu_:function lu_(d){this.a=d},
ly5:function ly5(d){this.a=d},
lxL:function lxL(d){this.a=d},
lxM:function lxM(d){this.a=d},
lxk:function lxk(){},
lvo:function lvo(d){this.a=d},
lv_:function lv_(d,e){this.a=d
this.b=e},
lvp:function lvp(d){this.a=d},
luZ:function luZ(d,e){this.a=d
this.b=e},
lvq:function lvq(d){this.a=d},
luX:function luX(d,e){this.a=d
this.b=e},
lvr:function lvr(d){this.a=d},
luW:function luW(d,e){this.a=d
this.b=e},
lvs:function lvs(d){this.a=d},
lvt:function lvt(d){this.a=d},
luV:function luV(d,e){this.a=d
this.b=e},
lvu:function lvu(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aUb:function aUb(d,e){this.c=d
this.a=e},
c0G:function c0G(){this.d=$
this.c=this.a=null},
iNM:function iNM(d){this.a=d},
iNr:function iNr(d){this.a=d},
iMV:function iMV(d,e){this.a=d
this.b=e},
iNq:function iNq(d){this.a=d},
iMW:function iMW(d,e){this.a=d
this.b=e},
iNs:function iNs(d){this.a=d},
iMU:function iMU(d,e){this.a=d
this.b=e},
lOM:function lOM(d){this.a=d},
lNN:function lNN(d){this.a=d},
lN8:function lN8(){},
lN9:function lN9(d){this.a=d},
lNa:function lNa(d){this.a=d},
lNb:function lNb(d,e){this.a=d
this.b=e},
lNd:function lNd(d,e){this.a=d
this.b=e},
lO6:function lO6(){},
lFQ:function lFQ(){},
lHU:function lHU(d){this.a=d},
lIh:function lIh(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lIT:function lIT(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lIs:function lIs(d){this.a=d},
lIy:function lIy(d){this.a=d},
lIu:function lIu(d){this.a=d},
lIj:function lIj(d){this.a=d},
lIt:function lIt(d,e,f){this.a=d
this.b=e
this.c=f},
lIv:function lIv(d,e){this.a=d
this.b=e},
lIw:function lIw(d,e){this.a=d
this.b=e},
lHi:function lHi(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lHV:function lHV(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHW:function lHW(d){this.a=d},
lHX:function lHX(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lKP:function lKP(d,e,f){this.a=d
this.b=e
this.c=f},
lKB:function lKB(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGc:function lGc(d,e){this.a=d
this.b=e},
VU:function VU(d,e,f){this.c=d
this.d=e
this.a=f},
dm8:function dm8(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ihs:function ihs(){},
drR:function drR(d,e,f){this.c=d
this.d=e
this.a=f},
iy5:function iy5(d,e,f){this.a=d
this.b=e
this.c=f},
dlj:function dlj(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
brE:function brE(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m0y:function m0y(){},
m0g:function m0g(d){this.a=d},
m_U:function m_U(d){this.a=d},
m_V:function m_V(d){this.a=d},
m_W:function m_W(d){this.a=d},
m1e:function m1e(d,e){this.a=d
this.b=e},
lZS:function lZS(d){this.a=d},
lZx:function lZx(d){this.a=d},
lZA:function lZA(d){this.a=d},
lZy:function lZy(d){this.a=d},
lZz:function lZz(d){this.a=d},
eec:function eec(d,e){this.c=d
this.a=e},
bRq:function bRq(d,e){this.c=d
this.a=e},
ee0:function ee0(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kOA:function kOA(d){this.a=d},
kOB:function kOB(d){this.a=d},
kOC:function kOC(d){this.a=d},
kOy:function kOy(d){this.a=d},
kOz:function kOz(d){this.a=d},
kOx:function kOx(d,e){this.a=d
this.b=e},
kOw:function kOw(d){this.a=d},
kOv:function kOv(d){this.a=d},
mdm:function mdm(d){this.a=d},
cmD:function cmD(d,e){this.c=d
this.a=e},
al7(d,e,f,g,h){return new D.Rm(d,h,e,g,f,null)},
n9i(d,e,f,g,h,i,j){return new D.Ro(g,i,j,d,h,!0,e,null,null,f,null)}},L,D,K,Au,R,F,A4,A5,A6,A7,Av,V,Aw,Ax,Ay,Az,AA,A8,AB,AC,AD,AE,AF,AG,AH,A9,W,AI,Z,AJ,Aa,AK,A_,AL,E,P,AM,X,M,S,A0,Ab,AN,Ac,H,AO,AP,Ad,AQ,T,Ae,Af,A1,AR,Ag,AS,AT,AU,Ah,AV,N,AW,U,Q,AX,AY,AZ,B_,B0,B1,Ai,Aj,Ak,B2,O,G,I,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Bc,Al,Bd,Am,Be,Bf,Bg,Bh,A2,A3,Bi,Bj,Bk,Bl,Bm,An,Ao
J=c[1]
B=c[0]
C=c[2]
Ap=c[1054]
Aq=c[1055]
Ar=c[1057]
As=c[583]
Y=c[372]
At=c[168]
A=a.updateHolder(c[35],A)
L=c[1063]
D=c[61]
K=c[641]
Au=c[1066]
R=c[615]
F=c[362]
A4=c[1072]
A5=c[1065]
A6=c[1074]
A7=c[1064]
Av=c[1073]
V=c[1070]
Aw=c[947]
Ax=c[1076]
Ay=c[1071]
Az=c[1075]
AA=c[1062]
A8=c[1069]
AB=c[1077]
AC=c[1078]
AD=c[910]
AE=c[409]
AF=c[793]
AG=c[1068]
AH=c[1079]
A9=c[457]
W=c[361]
AI=c[1027]
Z=c[420]
AJ=c[739]
Aa=c[599]
AK=c[355]
A_=c[394]
AL=c[1067]
E=c[246]
P=c[241]
AM=c[185]
X=c[307]
M=c[991]
S=c[192]
A0=c[280]
Ab=c[453]
AN=c[222]
Ac=c[331]
H=c[988]
AO=c[518]
AP=c[652]
Ad=c[353]
AQ=c[342]
T=c[221]
Ae=c[994]
Af=c[178]
A1=c[211]
AR=c[1023]
Ag=c[693]
AS=c[356]
AT=c[1020]
AU=c[1021]
Ah=c[1022]
AV=c[750]
N=c[348]
AW=c[171]
U=c[330]
Q=c[373]
AX=c[218]
AY=c[1019]
AZ=c[997]
B_=c[996]
B0=c[385]
B1=c[998]
Ai=c[255]
Aj=c[895]
Ak=c[315]
B2=c[210]
O=c[365]
G=c[360]
I=c[382]
B3=c[276]
B4=c[237]
B5=c[229]
B6=c[1018]
B7=c[202]
B8=c[1007]
B9=c[1008]
Ba=c[320]
Bb=c[162]
Bc=c[1032]
Al=c[1024]
Bd=c[1025]
Am=c[500]
Be=c[1037]
Bf=c[1030]
Bg=c[638]
Bh=c[540]
A2=c[1040]
A3=c[1041]
Bi=c[1042]
Bj=c[219]
Bk=c[163]
Bl=c[173]
Bm=c[1002]
An=c[311]
Ao=c[384]
A.cyx.prototype={
h(d){var x,w,v,u,t,s,r,q=null,p=D.c9(d)
if(p==null)p=$.c8()
x=p.a
w=new X.w(B.a([null,p.bX],y.L),C.n)
v=w.gO()
u=v==null?q:v
if(u==null){v=x.dx.v(0,this.d)
v.toString
u=v}t=D.Nn(w,36)
v=D.hJ(D.eN(x,u,t*0.36),p,w,Aa.aq,q)
s=w.gaq()
if(s==null)s=t*0.5
r=w.gP()
if(r==null)r=x.jd(u)
return B.b8(new D.fE(v,B.Q(B.bt(this.c,new B.bb(s,q,q,q,q,r,q,q,q)),q,q),C.C,q),t,q)}}
A.cz1.prototype={
h(d){var x,w,v,u,t,s,r=this,q=null,p=D.c9(d)
if(p==null)p=$.c8()
x=p.a
w=new A.eTJ(p)
v=B.S(d,C.z)
v=v==null?q:v.gR()
u=Math.max(0,w.$1(v==null?C.x:v)-w.$1(C.x))
w=p.c
w=Math.max(16,48+w.b*w.c)
t=w+u
s=new X.w(B.a([null,p.b4],y.L),C.n).gH()
v=r.e
return D.al2(AQ.px(q,!1,new A.eTG(r,p,t,!0,x),new A.eTH(p,s,x),q,r.d,q,new A.eTI(!0,t,w-12+u,x,p,s),v,!1,r.c),!0,q,q,r.x,q,q,q,q,v)}}
A.cyq.prototype={
h(d){var x,w,v,u,t,s,r=null,q=D.c9(d)
if(q==null)q=$.c8()
x=B.a([null,q.cY],y.L)
w=B.ag(y.C)
w.E(0,A_.ae)
v=new X.w(x,w)
u=q.b.f.I(v.gH())
t=v.V(d.q(y.I).w)
if(t==null)t=new B.af(16,8,16,0)
s=B.d(this.f,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(s!=null)return new B.n(t,B.J(r,r,r,D.oe(s,u.u(q.a.ax),new A.eR8(),r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)
return C.an}}
A.c_W.prototype={
p(){return new A.c0d()}}
A.c0d.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.b,w)
v=this.d=new G.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.c,w)
v=this.e=new G.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ciK(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jF(u.d).length===0)return D.XN(D.alc(C.aD,AA.xc,v,K.Ev,B.d(new E.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)),v,v,v)
u=w.c
u.toString
x=D.c9(u)
if(x==null)x=$.c8()
u=w.a
return new P.qL(u.c.a.c,u.d,new A.iFd(x),new A.iFe(w),M.lu,v)},
b69(){return new B2.t8(new A.iFM(this),new A.iFN(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.iKN(this,d),null,this.a.c.a.c,null)}}
A.dmp.prototype={
h(d){var x=this,w=null
return D.ym(w,!1,w,w,new A.iiZ(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,x.c.fN(x.e))}}
A.bpb.prototype={
h(d){var x,w,v,u,t=null,s=D.c9(d),r=(s==null?$.c8():s).a
s=this.c
x=this.d
w=s?0:-72
v=x?0:-72
u=D.c9(d)
w=B.dJ(v,new D.fE(D.eN(r,t,(u==null?$.c8():u).d.a.e),t,C.C,t),t,t,0,0,w,t)
v=y.p
u=B.a([],v)
if(!s)u.push(L.brp)
u.push(this.e)
return B.ea(new B.ac(C.N,t,C.a0,C.C,B.a([w,B.bt(B.h(u,C.k,t,C.b,C.f,0,C.c),new B.bb(t,t,t,t,t,r.w,t,t,t))],v),t),C.m,new A.dat(s,x,72,t))}}
A.dat.prototype={
jw(d){var x=this.d,w=-x,v=this.b?w:0,u=d.b
if(this.c)u+=x
return new B.y(w,v,d.a+x,u)},
k_(d){return d.b!==this.b||d.c!==this.c||d.d!==this.d}}
A.aUb.prototype={
p(){return new A.c0G()}}
A.c0G.prototype={
gc3(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dp()
v=P.uk(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc3()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bx(new A.iNM(this),null,this.gc3(),null)}}
A.VU.prototype={
aIf(d){var x,w,v,u,t,s,r,q,p,o,n=D.c9(d)
if(n==null)n=$.c8()
x=this.d
w=B.hQ(x)
v=w instanceof D.Ef&&w.e!=null?64:20
u=D.c9(d)
if(u==null)u=$.c8()
u=D.eN(n.a,null,u.d.a.e)
t=y.p
s=B.a([],t)
for(x=F.a_(x,0,y.l),r=J.P(x.a),x=x.b,q=new F.a0(r,x);q.B();){p=q.c
p=p>=0?new B.v(x+p,r.gF()):B.M(B.Y())
o=B.a([],t)
if(p.a>0)o.push(new D.Rj(v,20,null))
o.push(p.b)
C.d.D(s,o)}return new D.fE(u,B.h(s,C.k,null,C.b,C.f,0,C.c),C.C,this.a)},
h(d){var x=null
return D.XT(this.d,x,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.dm8.prototype={
h(b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8=null,a9=D.c9(b0)
if(a9==null)a9=$.c8()
x=a9.a
w=$.dp()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.ihs())
s=t<=0?60:C.i.a3(N.Tu(1,!0,t/60,0,0,2).d*60)
r=D.c9(b0)
r=D.eN(x,a8,(r==null?$.c8():r).d.a.e)
q=this.c
p=a9.b.r
o=x.w
n=B.d(q.aY(s),a8,a8,a8,a8,a8,a8,a8,a8,a8,p.u(o),a8,a8,a8,a8,a8)
m=y.p
l=B.a([],m)
for(u=F.a_(u,0,y.q),k=J.P(u.a),u=u.b,j=new F.a0(k,u),i=y.O,h=this.e,g=x.r,f=q.a===H.ao,e=w.a,d=w.b,w=w.c;j.B();){a0=j.c
a0=a0>=0?new B.v(u+a0,k.gF()):B.M(B.Y())
a1=a0.a
a2=a0.b
a0=B.U(B.an(v),B.aw(v),B.aG(v)+a1,0,0,0,0)
a0=q.gcs()[B.b5(a0)-1]
a3=q.aY(a2)
a4=""+a1
a5=B.U(B.an(v),B.aw(v),B.aG(v)+a1,0,0,0,0)
a5=a5.a===e&&a5.b===d&&a5.c===w
if(h){a6=B.U(B.an(v),B.aw(v),B.aG(v)+a1,0,0,0,0)
a6=(f?H.ce[B.b5(a6)-1]:q.gcs()[B.b5(a6)-1])[0]}else{a6=B.U(B.an(v),B.aw(v),B.aG(v)+a1,0,0,0,0)
a6=f?H.ce[B.b5(a6)-1]:q.gcs()[B.b5(a6)-1]}a7=B.U(B.an(v),B.aw(v),B.aG(v)+a1,0,0,0,0)
a4=B.h(B.a([new G.br(1,C.a9,new A.drR(a2/s,a5,new F.ay("today-day-slot-"+a4,i)),a8),new B.N(a6,a8,p.u(a7.a===e&&a7.b===d&&a7.c===w?g:o),a8,a8,a8,a8,a8,a8,a8,1,a8,a8,a8,a8,a8,new F.ay("today-day-label-"+a4,i))],m),C.h,a8,C.b,C.j,6,C.c)
l.push(new G.br(1,C.a9,new B.dj(new B.fZ(a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a0+", "+a3,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,C.o,a8,a8,a8,a8),!1,!1,a8,!0,!1,a4,a8),a8))}return new D.fE(r,new B.n(Ag.f5,B.h(B.a([n,G.R(G.D(l,C.k,A2.AK,C.b,C.j,0,a8,a8),1)],m),C.k,a8,C.b,C.j,4,C.c),a8),C.C,M.iO)}}
A.drR.prototype={
h(d){var x=null,w=D.c9(d),v=(w==null?$.c8():w).a
return B.Q(new B.u(16,x,new F.a5(new A.iy5(this,v,this.d?v.Q:AW.rL(v.y,B.a([v.f],y.bT),3.1)),x),x),x,x)}}
A.dlj.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=D.c9(d)
if(q==null)q=$.c8()
x=q.a
w=s.d
v=w||s.e?D.crQ(x):x.f
u=D.c9(d)
v=D.eN(x,v,(u==null?$.c8():u).d.a.d-4).jI(0.25)
t=v.cvl(w?0.25:0,0)
v=B.a([G.R(B.d(s.c,r,r,r,r,r,r,r,r,r,q.b.d.u(x.r),r,r,r,r,r),1)],y.p)
if(w){w=s.f?A7.aC3:A7.aBI
v.push(B.b6(w,r,r,x.Q,r,r,r,r,r,r,r,16,r,r))}return D.j2(new B.n(C.dD,G.D(v,C.h,r,C.b,C.j,8,r,r),r),t)}}
A.brE.prototype={
gfh(){var x=this.d
return x===$?this.d=AM.zK(new A.m0y()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.S()},
cI(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cI=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghY())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(D.csq(new A.m0g(r),p,y.y),$async$cI)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jy()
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
return B.aq($async$cI,w)},
bw(d){return this.bmG(d)},
bmG(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$bw=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(u.cI(),$async$bw)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.as!=null?4:5
break
case 4:t.fg(null)
x=6
return B.ae($.aE.gpp(),$async$bw)
case 6:case 5:if(u.c!=null)u.a.c.fc(d)
case 1:return B.ap(v,w)}})
return B.aq($async$bw,w)},
du(d){return this.cHp(d)},
cHp(d){var x=0,w=B.ar(y.H),v=this,u,t
var $async$du=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=v.a.c.as
u=u==null?null:u.b.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.ae(v.cI(),$async$du)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.fg(d)
return B.ap(null,w)}})
return B.aq($async$du,w)},
hl(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===H.d7){w=w.as
w=(w==null?null:w.ghY())===!0&&x.a.c.jy()}else w=v
else w=v
else w=v
if(w){AN.wr()
w=x.gfh()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
D.n1c(w,new E.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(H.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fc(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
i8(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=new E.e(n.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.u)
for(v=0;v<4;++v){u=H.bJ[v]
t=new E.e(p.a.c.b.b)
s=u.a
w.push(new D.Nl([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],new A.m1e(p,u),new B.c4(A5.rq[s],o,o,o,o,o,o,o,o,o,o,o,o,o),o))}t=new E.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
s=B.b6(R.fH,o,o,o,o,o,o,o,o,o,o,o,o,o)
w.push(new D.Nl(t,A.lty(p),s,o))
w.push(new D.Nl(new E.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.gip(),B.b6(AY.ow,o,o,o,o,o,o,o,o,o,o,o,o,o),o))
t=p.a.c
if(t.as!=null){t=new E.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=B.b6(R.cW,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=p.c
r.toString
q=S.et()
w.push(new D.Nl(t,p.gic(),s,A0.ie(r,new B.cH(C.cT,!S.et(),!1,!1,q,C.aO),!0)))}D.o5x(x,w,n)},
giB(){var x,w=new E.e(this.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=S.et()
return D.G1(Am.k4,null,this.gkT(),null,w+"  "+A0.ie(v,new B.cH(C.fa,!S.et(),!1,!1,x,C.aO),!0))},
jR(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b6(Au.FY,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new E.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new E.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=D.XN(D.alc(B.a([D.la(B.d(N.T(u).ghV(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Al.v9,!1,s,r.gdV())],y.p),x,w,K.al0,v),s,s,s)
r=v
break
case 0:r=new E.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(L.ekC)
r=B.J(s,s,s,D.XT(x,s,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bx(new A.lZS(this),null,this.a.c,null)}}
A.eec.prototype={
h(d){var x,w,v=null,u="Stint",t=D.c9(d)
if(t==null)t=$.c8()
x=t.a
w=B.b8(new D.fE(D.eN(x,x.y,18),B.Q(B.b6(B9.r7,v,v,x.z,v,v,v,v,v,v,v,19,v,v),v,v),C.C,v),36,v)
if(!this.c)return B.J(v,v,v,w,!1,v,v,v,v,v,!1,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
return B.J(v,v,v,G.D(B.a([w,new G.at(1,C.R,B.d(u,v,v,v,v,v,v,v,v,v,t.b.c.u(x.r),v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bRq.prototype={
p(){return new A.ee0(new B.al(null,y.t))}}
A.ee0.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=P.uz(x,v.a.c,$.obo())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bx(new A.kOA(this),null,this.gfw().b,null)}}
A.cmD.prototype={
p(){var x=null,w=y.cl
return new A.brE(new G.cC(I.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","a2Y(c)","A(ha)","~()","bX<~>()","eC(c,C)","a5()","M_(c)","At(c)","b9(c,cC,~()?)","a5(c,b?)","kd<l>(c,C)","al5<~>(b(c))","Rm(c)","kc<a8?>(c,b?)","ji(c,jt)","aZX()","yq(c,C)","bpb(c,x)","al4(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","XV(c,~(),A)","b_3(c)","fg(c)","~(el)","~(ek)","hu(c,C)","hu(c)","~(en)","aUb(c)","hn(c,b?)","~(ef)","l(r,ff)","~(ew?)","VU(c,iF<aX>)","~(bV)","ald(c,e0)","t(c,bV,Z<V>)","b(l,l,l,ww)","fE(c,C)","~(ew)","a32(b)","At(c,C)","al_(c,b?)","I2(dD)","~(eT)"])
A.eTJ.prototype={
$1(d){var x=null,w=B.cy(x,x,x,x,B.bf(x,x,x,x,x,x,x,x,x,this.a.b.d,"0"),C.W,C.U,x,d,C.Q),v=w.kp().gaX()
w.m()
return v},
$S:589}
A.eTG.prototype={
$3(d,e,f){var x,w,v,u=this,t=null,s=u.b,r=B.a([null,s.b4],y.L),q=y.C,p=B.aS(e,q),o=u.a.x==null
if(o)x=N.cd(d)
else x=!0
if(x)p.E(0,A_.ae)
w=new X.w(r,p)
r=D.q7(w,B.dl(u.c,t))
p=e.k(0,C.G)
q=B.aS(e,q)
if(o)o=N.cd(d)
else o=!0
if(o)q.E(0,A_.ae)
o=w.gO()
s=D.hJ(D.Qr(s,q,w.gae(),o,t),s,w,Aa.aq,t)
o=w.V(d.q(y.I).w)
q=o==null?C.cP:o
o=G.R(new B.a7(C.F,t,t,f,t),1)
x=w.gaq()
if(x==null)x=18
v=u.e
return new B.t(r,new D.XX(s,!p,new B.n(q,G.D(B.a([o,Ab.aE,D.pX(d,AL.ex,u.d?v.w:v.x,x),Ab.aE],y.p),C.h,t,C.b,C.j,0,t,t),t),t),t)},
$S:352}
A.eTH.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.d.I(this.b).u(this.c.w),x,x,x,x,x)},
$S:59}
A.eTI.prototype={
$2(d,e){var x=this,w=null,v=e.d.k(0,C.t),u=x.a,t=u?C.b4:C.a2,s=N.be(d),r=x.d,q=v?D.nkY(r,C.n,w).l3(10):D.eN(r,w,10).jI(0.25).be7(r.d.C(0),0,0,0),p=x.e.b.d.I(x.f)
if(!u)u=r.x
else u=e.c?r.w:r.r
return B.bZ(new B.t(new B.C(s.a.a,1/0,0,1/0),new B.u(w,x.b,B.Q(new B.u(w,x.c,D.j2(new B.n(C.cG,B.Q(B.d(e.b,w,w,w,w,w,w,w,w,w,p.cE(u,Y.a6),w,w,w,w,w),w,1),w),q),w),w,1),w),w),t,w,w,w,w,w,!0)},
$S:z+15}
A.eR8.prototype={
$2(d,e){var x=null
return B.d(d,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x)},
$S:26}
A.iFd.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.e.u(w.a.w),C.a1,x,x,x,x)},
$S:59}
A.iFe.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.aW(t[5],u)
x=t[2]
w=x==="maya"?O.cg:O.f0
x=v.cZ(x)
v=t[0]
return D.ofW(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.iFM.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.iFN.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return G.D(B.a([G.R(D.bxO(e,!0,x,x,x,x,x,x,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,x,x,x,!1,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,I.bg,x),1),D.G1(AI.qd,x,f,x,new E.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+9}
A.iKN.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.iKq(x,v,this.b),null,v,null)},
$S:12}
A.iKq.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2=this.a,a3=this.b,a4=a2.a.c.a.c.jF(a3.b.a),a5=a2.a.c.a.c.x===H.h8,a6=B.a2(this.c,C.aa,y.w).w.a.a>=600,a7=a3.b,a8=a3.c?a3.jl(new E.e(a2.a.c.a.c.b.b)):C.dE,a9=a2.a,b0=a9.c,b1=D.b_f(C.aD,a2.giv(),B.d(new E.e(b0.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h))
if(a5){b0=a6?h:a2.b69()
x=b0
b0=a9
a9=x}else{a9=b0.c
a9.toString
b0=S.et()
b0=A0.ie(a9,new B.cH(C.cT,!S.et(),!1,!1,b0,C.aO),!0)
a9=a3.ghY()?a2.a.c.gic():h
w=a2.a
b0=D.n9m(D.Ks(!1,B.d(new E.e(w.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),AG.pl,h,a9),b0)
a9=b0
b0=w}b0=b0.c.a.c
w=b0.x
b0=b0.b.b
v=y.p
b0=B.a([D.n9k(new A.iHX(a2),w.a,B.a([B.d(new E.e(b0).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new E.e(b0).pL(a4.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a5){a3=B.a([a2.ciK()],v)
if(a6)a3.push(a2.b69())
C.d.D(b0,a3)}else{w=D.eTn(B.d(a7.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.b6(A8.aC5,h,h,h,h,h,h,h,h,h,h,h,h,h),K.Be)
u=new E.e(a2.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=D.bxO(a2.gee(),!0,h,a8.v(0,"title"),h,h,h,h,h,h,h,u,h,1,h,new A.iHY(a2,a3),h,h,!1,h,h,I.bg,h)
t=new E.e(a2.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=D.n9l(a2.giP(),h,h,t,7,3,new A.iI_(a2,a3))
s=new E.e(a2.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=D.nuo($.dp(),a8.v(0,"due"),r,s,q,a3.gqJ(),a7.f)
s=D.cyp(B.d(new E.e(a2.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
r=C.q.G(a7.r,5,480)
r=B.a([s,new B.a7(C.F,h,h,D.nux(480,5,new A.iI0(a3,a7),new E.e(a2.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),5,r,112),h)],v)
p=a8.v(0,"estimate")
if(p!=null)r.push(new A.cyq(p,h))
s=B.h(r,C.k,h,C.b,C.j,8,C.c)
r=a2.a.c.a.c.b.b
o=D.cyp(B.d(new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
r=new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.T)
for(m=y.D,l=0;l<3;++l){k=M.j5[l]
j=new E.e(a2.a.c.a.c.b.b)
n.push(new D.Eg(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=B.h(B.a([o,D.n9h(!0,new A.iI1(a3,a7),n,a7.w,r,y.W)],v),C.k,h,C.b,C.j,8,C.c)
o=D.cyp(B.d(new E.e(a2.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
n=B.a([],v)
for(m=a7.x.a,l=0;l<3;++l){i=H.hR[l]
j=new E.e(a2.a.c.a.c.b.b)
n.push(new D.al1(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iI2(a3,i),h))}o=B.h(B.a([o,Ak.hX(n,I.av,C.w,8,8)],v),C.v,h,C.b,C.j,8,C.c)
n=a2.a.c.a.c.b.b
m=a7.y
j=a7.z
n=B.a([D.ym(m,!1,h,h,new A.iI3(a3,a7),!1,h,!1,h,h,B.d(new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,new B.a6(!0,new B.fK(!0,D.nuk(new A.iI4(a3,a7),h,m),h),h),h),D.ym(h,!1,h,h,new A.iI5(a3,a7),!1,h,!1,h,h,B.d(new E.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),j,new B.a6(!0,new B.fK(!0,D.nuE(new A.iI6(a3,a7),h,j),h),h),h)],v)
if(j){m=a2.a.c.a.c.b.b
n.push(new A.dmp(new E.e(m),new E.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a7.Q,new A.iI7(a3),h))}C.d.D(b0,B.a([new B.a7(C.F,h,h,w,h),u,t,new F.a5(new A.iI8(a2,a7,a8,a3),h),q,s,r,o,D.XT(n,h,h)],v))}return G.pM(!1,A.al7(B.h(b0,C.k,h,C.b,C.j,20,C.c),a9,!1,!0,b1),new A.iIa(a2),y.X)},
$S:z+14}
A.iIa.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.iHX.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=Bf.lo[d]
x.W()
return null},
$S:2}
A.iHY.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iI_.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iI8.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.x:x).a_(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new E.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=y.s
s=B.a([],t)
for(r=0;r<3;++r)s.push(H.bh[r].a)
q=m.c
p=m.d
o=y.N
s=D.n9a(x.a.c.a.c.gkX(),q.v(0,"project"),l,v,new A.iGk(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new E.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new E.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(H.bS[r].a)
return G.bd(I.L,B.a([new B.u(k,l,s,l),new B.u(k,l,D.n9a(x.a.c.a.c.gkU(),q.v(0,"assignee"),v,n,new A.iGl(p,u),t,!0,u.e,o),l)],y.p),I.av,C.w,I.L,20,16,l)},
$S:z+5}
A.iGk.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iGl.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iI0.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oD(C.i.a3(d))
x.W()}},
$S:91}
A.iI1.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d)
x.W()
return null},
$S:z+27}
A.iI2.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iI3.prototype={
$0(){var x=this.a,w=this.b
x.b=w.n3(!w.y)
x.W()
return null},
$S:0}
A.iI4.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d===!0)
x.W()
return null},
$S:23}
A.iI5.prototype={
$0(){var x=this.a,w=this.b
x.b=w.ni(!w.z)
x.W()
return null},
$S:0}
A.iI6.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iI7.prototype={
$1(d){var x=this.a
x.b=x.b.oI(d)
x.W()
return null},
$S:2}
A.iiZ.prototype={
$0(){return this.blI()},
blI(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:r={}
q=v.a
p=q.e
r.a=new N.ew(C.q.ct(p,60),C.q.a5(p,60),0)
p=new A.ij3(r,q)
u=v.b
t=y.aX
x=B.a2(u,C.aa,y.w).w.a.a<600?2:4
break
case 2:x=5
return B.ae(D.noq(p,u,new A.iiD(r,q),q.d,t),$async$$0)
case 5:x=3
break
case 4:x=6
return B.ae(D.csq(new A.iiE(r,q,p),u,t),$async$$0)
case 6:case 3:s=e
if(s!=null&&u.e!=null)q.f.$1(s.a*60+s.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.ij3.prototype={
$1(d){return new Ai.fg(new A.iiT(this.a,this.b),null)},
$S:7}
A.iiT.prototype={
$2(d,e){var x=this.a
return B.Q(D.nuG(1,new A.iiS(x,e),this.b.d,x.a),null,null)},
$S:598}
A.iiS.prototype={
$1(d){return this.b.$1(new A.iiR(this.a,d))},
$S:z+39}
A.iiR.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.iiD.prototype={
$1(d){var x=null
return D.Ks(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.iil(this.a,d))},
$S:z+8}
A.iil.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x)
return null},
$S:0}
A.iiE.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return D.bxj(B.a([new D.BG(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.iij(d),!1,!1),new D.BG(B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.iik(this.a,d),!0,!1)],y.i),u,v)},
$S:z+1}
A.iij.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.iik.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x)
return null},
$S:0}
A.kgB.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aY(C.i.a3(d))},
$S:4}
A.lmE.prototype={
$1(d){var x=this.a.f.gbd()
return x==null?null:x.iS()},
$S:96}
A.lmD.prototype={
$1(d){return A.nlo(new A.lmb(this.a))},
$S:103}
A.lmb.prototype={
$1(d){var x=this.a
return new B.bx(new A.llX(x),null,x.a.c,null)},
$S:139}
A.llX.prototype={
$2(d,e){return new F.a5(new A.llI(this.a),null)},
$S:z+10}
A.llI.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return T.vY(new A.llc(w,x),new A.lle(),new A.llf(w),new A.llg(w,x),462,new A.llh(w),v,null,y.N)},
$S:z+11}
A.llh.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.llg.prototype={
$1(d){var x=this.a
return x.gfh().rF(A.oB2(x),this.b)},
$S:7}
A.lle.prototype={
$1(d){return D.n9f(d,null,y.H)},
$S:z+12}
A.llc.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new F.a5(new A.lks(e,x),null),this.b)},
$S:85}
A.lks.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_W(this.b,x,new F.ay(x,y.O))}return x},
$S:10}
A.llf.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=D.b_f(C.aD,v,B.d(new E.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===M.eq&&t.gjo().length!==0
x=B.b6(B8.v4,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new E.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.al7(A.oHd(B3.oY(D.alc(C.aD,x,B.d(new E.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),K.Ev,w),!1,!1,!1,t)),v,!1,!1,s)},
$S:z+13}
A.lfO.prototype={
$0(){return A.nQY(this.a)},
$S:0}
A.lhg.prototype={
$1(d){return d.lm()},
$S:z+0}
A.ljS.prototype={
$1(d){var x=this.a.a.c
new A.lil(d).$1(x.c)
x.W()
return null},
$S:1}
A.lil.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.ljT.prototype={
$1(d){var x,w=null,v=this.a,u=A.oAA(v),t=this.b,s=t.giZ(),r=v.a
if(s===0)t=new E.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new E.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(s).dL(t.giZ())+")"}u=D.la(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),V.G3,!1,w,u)
t=v.a.c
s=t.e
r=B.b6(s?R.es:Ay.tz,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,D.la(B.d(s?new E.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.lij(v))]
return Af.tr(C.d.gai(x),w,w,8,C.d.gb6(x),12)},
$S:z+7}
A.lij.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.ljU.prototype={
$1(d){var x=this.a.a.c
new A.lii().$1(x.c)
x.W()
return null},
$S:3}
A.lii.prototype={
$1(d){return d.a=M.fn},
$S:z+0}
A.ljV.prototype={
$1(d){var x=this.a.a.c
new A.lih(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lih.prototype={
$1(d){return d.d=d.d.dX(B.cu([this.a],y.X))},
$S:z+0}
A.ljW.prototype={
$1(d){var x=this.a.a.c
new A.lig(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lig.prototype={
$1(d){return d.e=d.e.dX(B.cu([this.a],y.X))},
$S:z+0}
A.ljY.prototype={
$0(){return this.a},
$S:z+16}
A.ljZ.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=(e.b-1080)/2,r=u.a
if(s>r)r=s
x=B.aL(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(D.b_8(B.d(new E.e(u.f.a.c.b.b).oo(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return Ba.t9(0,t,C.m,t,C.u,t,I.h6,t,t,t,!1,t,C.y,!1,B.a([new G.Cl(new B.K(r,24,r,32+u.b.r.d),new Bb.LZ(B.a([new Bj.ob(B.h(x,C.k,t,C.b,C.j,16,C.c),t),Bk.Jl(new A.lif(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+17}
A.lif.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.bpb(e===0,e===x.length-1,A.ozY(this.b,w),new F.ay("task-slab-row-"+w.a,y.O))},
$S:z+18}
A.lag.prototype={
$1(d){return d.a===this.a.e},
$S:94}
A.lah.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.lai.prototype={
$0(){var x=this.a,w=this.b
return A.bq6(x,w,new A.l9Q(x,w,this.c))},
$S:0}
A.l9Q.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.laj.prototype={
$0(){return A.nQM(this.a,this.b)},
$S:0}
A.l9a.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.l9c.prototype={
$1(d){return d.y},
$S:z+2}
A.l9d.prototype={
$0(){var x=this.a,w=this.b
return A.bq6(x,w,new A.l8M(x,w,this.c))},
$S:0}
A.l8M.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l9e.prototype={
$0(){return A.ejJ(this.a,this.b)},
$S:0}
A.l9f.prototype={
$0(){return A.nQM(this.a,this.b)},
$S:0}
A.laF.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.cyw(AF.nT,null,e,null,w+(x===H.ao?"\u060c ":" \xb7 ")+this.b)},
$S:z+20}
A.lh1.prototype={
$0(){var x=this.a,w=x.a.c.oL(this.b),v=x.gfh(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
D.n1c(v,new E.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new E.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lgQ(x,w))},
$S:0}
A.lgQ.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lgt.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=F.a_(H.bh,0,y.P),w=J.P(x.a),x=x.b,v=new F.a0(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Y())
t.a=null
r=s.b
t.a=r
s=L.UE[C.q.a5(s.a,5)]
p.push(new D.Ef(new B.N(E.aW(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.cyx(Aw.Ca,s,q),q,q,new A.lgh(t,d),!1,q,q,q,!1,q,q,q))}return D.XT(p,q,q)},
$S:z+21}
A.lgh.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x.a)
return null},
$S:0}
A.lgu.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.lfu.prototype={
$0(){return A.lbm(this.a)},
$S:9}
A.ldV.prototype={
$1(d){return new Ai.fg(new A.ldx(this.a,this.b),null)},
$S:z+22}
A.ldx.prototype={
$2(d,e){return B.h(B.a([new F.a5(new A.ld3(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:125}
A.ld3.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
w=e.b/(x==null?C.x:x).a_(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new E.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.d)
for(q=y.F,p=0;p<3;++p){o=M.iX[p]
n=new E.e(x.a.c.b.b)
r.push(new D.ru(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=D.b_9(r,u,new A.lcr(t,q),s,y.b3)
u=new E.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.a)
for(m=y.Y,p=0;p<3;++p){o=M.j0[p]
l=new E.e(x.a.c.b.b)
n.push(new D.ru(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=D.b_9(n,u,new A.lct(t,q),r,y.B)
r=new E.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=D.n99(j,j,l.gkX(),r,new A.lcu(t,q),m,j,t.c,k)
l=new E.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bS[p].a)
return G.bd(I.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,D.n99(j,j,x.a.c.gkU(),l,new A.lcv(t,q),n,j,t.d,k),j)],y.p),I.av,C.w,I.L,16,24,j)},
$S:z+5}
A.lcr.prototype={
$1(d){return this.b.$1(new A.lbI(this.a,d))},
$S:z+23}
A.lbI.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lct.prototype={
$1(d){return this.b.$1(new A.lbH(this.a,d))},
$S:z+24}
A.lbH.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lcu.prototype={
$1(d){return this.b.$1(new A.lbG(this.a,d))},
$S:17}
A.lbG.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lcv.prototype={
$1(d){return this.b.$1(new A.lbF(this.a,d))},
$S:17}
A.lbF.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ldU.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.Mr(new E.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.ldy(x,d)),new B.Mr(new E.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.ldz(this.a,x,d))],y.J)},
$S:403}
A.ldy.prototype={
$0(){A.nQY(this.a)
this.b.$0()},
$S:0}
A.ldz.prototype={
$0(){var x=this.b.a.c
new A.ld4(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.ld4.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m4C.prototype={
$2(d,e){var x=null
return G.a3(new B.t(new B.C(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+25}
A.mcH.prototype={
$1(d){var x,w,v,u,t=null,s=this.a,r=s==null?t:s.$1(new A.mcc(d,this.c))
if(r==null)r=A4.Xg
s=B.a([this.b.$1(d)],y.p)
x=J.cw(r)
if(x.gf8(r)){w=x.gb6(r).b
s.push(D.Ks(!1,B.d(x.gb6(r).a,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,w))}for(x=x.gBV(r),x=B.fm(x,1,t,x.$ti.l("cs.E")),w=x.$ti,x=new B.dh(x,x.gag(0),w.l("dh<cs.E>")),w=w.l("cs.E");x.B();){v=x.d
if(v==null)v=w.a(v)
u=v.b
s.push(new D.At(new B.N(v.a,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,!1,!1,K.a3b,t))}return G.a3(B.h(s,C.k,t,C.b,C.f,24,C.c),C.m,t,C.u,t,t,t,t,t,t,!1,C.y)},
$S:z+26}
A.mcc.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcI.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.mca(d,r.e))
if(o==null)o=A4.Xg
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=G.a3(r.c.$1(d),C.m,q,C.u,q,q,q,q,q,q,!1,C.y)
w=B.a([],y.i)
for(v=J.iI(o),u=v.gBV(o),u=B.fm(u,1,q,u.$ti.l("cs.E")),t=u.$ti,u=new B.dh(u,u.gag(0),t.l("dh<cs.E>")),t=t.l("cs.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.BG(new B.N(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.BG(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.mcb(d),!1,!1))
if(v.gf8(o))w.push(new D.BG(B.d(v.gb6(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb6(o).b,!0,!1))
return D.bxj(w,x,p)},
$S:z+1}
A.mca.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcb.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lyy.prototype={
$1(d){var x=this.a.a.c
x.w=Ae.eL[d]
x.W()
return null},
$S:2}
A.lyz.prototype={
$0(){return new F.a5(new A.lye(this.a,this.b,this.c),null)},
$S:z+6}
A.lye.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(G.D(B.a([G.R(i,1),new B.u(280,n,A.nRr(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nRr(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=D.c9(m)
x=(m==null?$.c8():m).b
m=h.c
m.toString
m=D.c9(m)
if(m==null)m=$.c8()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=B5.vd(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.x:i).a_(1)
i=h.a.c.b.b
s=new E.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(i).gn7()
q=D.nur(n,s,n,u.b,n,new E.e(i).pu(w,v),160*C.i.G(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new E.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.e.u(m.a.w),n,n,n,n,n),B.d(new E.e(h.a.c.b.b).aY(v),n,n,n,n,n,n,n,n,n,x.c,n,n,n,n,n),B.d(new E.e(h.a.c.b.b).oZ(w,v),n,n,n,n,n,n,n,n,n,x.f,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(G.D(B.a([q,G.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oCx(h,h.a.c.Q))
i=A.lty(h)
m.push(D.Ks(!1,B.d(new E.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),Z.el,n,i))
m=D.XN(B.h(m,C.k,n,C.b,C.j,12,C.c),n,n,n)
h=A.oBE(h,l)
m=l?G.D(B.a([G.R(m,2),G.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.oxV(h)
if(m==null){m=B.a([new A1.hI(A.nPp(h),150,8,n),A.nP4(h)],k)
if(o!=null)m.push(o)
m.push(A.nOL(h,220))}else{i=B.aL(A.nPp(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A1.hI(i,150,8,n),new A1.hI(B.a([A.nP4(h),A.nOL(h,Math.max(220,m*7/12-57))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lst.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.lsu.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=D.c9(p)
if(p==null)p=$.c8()
x=q.c
x.toString
x=D.c9(x)
if(x==null)x=$.c8()
w=p.b.e.u(x.a.r)
x=this.b
p=B.bf(r,r,r,r,r,r,r,r,r,w,x)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=B7.ks(r,p,v,u==null?C.x:u)
q=q.a.c
s=new E.e(q.b.b).p6(q.Q,!0)
return B.d(t<=e.b?x:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,w,C.a1,r,r,r,r)},
$S:100}
A.lsv.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lrK.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:113}
A.lrJ.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.lyN.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:4}
A.ltH.prototype={
$0(){return A.lsK(this.a)},
$S:9}
A.ltl.prototype={
$1(d){return new A.aUb(this.a.a.c,this.b)},
$S:z+28}
A.ltk.prototype={
$1(d){return B.a([new B.Mr(new E.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.lt4(this.b,d))],y.J)},
$S:401}
A.lt4.prototype={
$0(){var x=this.a.gbd()
x=x==null?null:x.a.c.oy(x.gc3())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lu_.prototype={
$0(){return A.lxz(this.a)},
$S:9}
A.ly5.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.bxj(B.a([new D.BG(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lxL(d),!1,!1),new D.BG(B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lxM(d),!0,!0)],y.i),x,v)},
$S:z+1}
A.lxL.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.lxM.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.lxk.prototype={
$1(d){return new B.n(AD.Kv,d,null)},
$S:25}
A.lvo.prototype={
$1(d){var x=this.a
new A.lv_(x,d).$0()
x.W()
return null},
$S:z+44}
A.lv_.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lvp.prototype={
$1(d){var x=this.a
new A.luZ(x,d).$0()
x.W()
return null},
$S:8}
A.luZ.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lvq.prototype={
$1(d){var x=this.a
new A.luX(x,d).$0()
x.W()
return null},
$S:z+30}
A.luX.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lvr.prototype={
$1(d){var x=this.a
new A.luW(x,d).$0()
x.W()
return null},
$S:3}
A.luW.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lvs.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:z+31}
A.lvt.prototype={
$1(d){var x=this.a
new A.luV(x,d).$0()
x.W()
return null},
$S:8}
A.luV.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lvu.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?G.D(B.a([G.R(B.h(B.a([v,u,t],s),C.k,w,C.b,C.j,24,C.c),2),G.R(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.h(B.a([v,r,u,t],s),C.k,w,C.b,C.j,24,C.c)},
$S:50}
A.iNM.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new E.e(p),n=q.gc3(),m=n.f?n.jl(o):C.dE,l=o.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),k=n.r?r:E.qN(n.a,n.b),j=B.U(2020,1,1,0,0,0,0),i=B.U(2040,12,31,0,0,0,0)
k=D.nup($.dp(),m.v(0,"start"),j,r,l,i,n.gpE(),k)
i=o.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
l=n.c
j=C.q.ct(l,60)
l=C.q.a5(l,60)
x=m.v(0,"end")
w=o.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=n.d
v=B.a([],y.Z)
for(u=y.R,t=0;t<3;++t){s=H.bh[t]
v.push(new D.ru(s.a,new B.N(E.aW(s.b,p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),u))}p=D.b_9(v,w,new A.iNq(q),n,y.N)
n=o.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
w=o.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([k,new A.cz1(new N.ew(j,l,0),new A.iNr(q),i,x,r),p,D.n9l(r,m.v(0,"note"),w,n,5,2,new A.iNs(q))],y.p),C.k,r,C.b,C.f,16,C.c)},
$S:88}
A.iNr.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gc3()
new A.iMV(x,d).$0()
w.W()}},
$S:z+32}
A.iMV.prototype={
$0(){var x=this.b
return this.a.gc3().c=x.a*60+x.b},
$S:0}
A.iNq.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMW(x,d).$0()
w.W()
return null},
$S:1}
A.iMW.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.iNs.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMU(x,d).$0()
w.W()
return null},
$S:1}
A.iMU.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.lOM.prototype={
$0(){return new F.a5(new A.lNN(this.a),null)},
$S:z+6}
A.lNN.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3=null,b4=B.S(b5,C.z)
b4=b4==null?b3:b4.gR()
x=(b4==null?C.x:b4).a_(1)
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
if(t.length===0)q.push(D.ym(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.oDR(b4,t[o]))
p=b4.a.c.b.b
m=B.d(new E.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3)
p=n===0?b3:new E.e(p).o1(new B.aV(t,new A.lN8(),B.aN(t).l("aV<1>")).gag(0),t.length)
p=p==null?b3:B.d(p,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3)
q.push(D.ym(b3,!1,b3,B_.TO,new A.lN9(b4),!1,b3,b3,b3,p,m,b3,b3,b3))
l=new A.VU(s,q,AZ.il)
k=b4.a.c.go2()
q=new E.e(b4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(D.ym(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=F.a_(k,0,y._),n=J.P(p.a),p=p.b,m=new F.a0(n,p),j=y.w,i=y.ch,h=y.O;m.B();){g=m.c
g=g>=0?new B.v(p+g,n.gF()):B.M(B.Y())
f=g.a
e=g.b
g=b4.c.q(i)
g=g==null?b3:g.w.c
if(g==null)g=$.c8()
d=b4.c.q(i)
d=d==null?b3:d.w.c
if(d==null)d=$.c8()
d=d.a.dx.v(0,L.UE[C.q.a5(f,5)])
d.toString
d=D.eN(g.a,d,7)
g=b4.a.c.b.b
a0=e.a
a1=E.aW(a0[3],g)
g=new E.e(g).nQ(e)
a2=b4.c
a2.toString
a2=B.a2(a2,C.z,j)
a2=a2==null?b3:a2.w
a2=a2==null?b3:a2.gR()
if((a2==null?C.x:a2).a_(1)>=1.5)a2="\n"
else a2=b4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new D.Ef(new B.N(a1,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(g+a2+b4.a.c.c7(a0[4]),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.u(14,14,new D.fE(d,b3,C.C,b3),new F.ay("today-blocks-lead-"+f,h)),b3,b3,b3,!1,b3,b3,b3,!1,b3,b3,b3))}s.push(D.ym(b3,!1,b3,Aq.rb,new A.lNa(b4),!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
a3=new A.VU(q,s,A3.ny)
a4=b4.a.c.gmO()
s=new E.e(b4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a4.length===0)q.push(D.ym(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=a4.length,o=0;o<a4.length;a4.length===p||(0,B.H)(a4),++o){a5=a4[o]
n=b4.a.c.b.b
m=E.aW(a5.b,n)
n=new E.e(n).gcs()[B.b5(a5.f)-1]
i=b4.c
i.toString
i=B.a2(i,C.z,j)
i=i==null?b3:i.w
i=i==null?b3:i.gR()
if((i==null?C.x:i).a_(1)>=1.5)i="\n"
else i=b4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new D.Ef(new B.N(m,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(n+i+b4.a.c.c7(a5.d),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.c4(B1.qb,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,new F.ay("today-later-lead-"+a5.a,h)),b3,b3,new A.lNb(b4,a5),!1,b3,b3,b3,!1,b3,b3,b3))}a6=new A.VU(s,q,A3.nA)
s=new E.e(b4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(p=F.a_(H.bS,0,y.P),n=J.P(p.a),p=p.b,m=new F.a0(n,p);m.B();){j=m.c
j=j>=0?new B.v(p+j,n.gF()):B.M(B.Y())
a7=j.b
i=a7.a
g=b4.a.c
d=g.b.b
a0=a7.b
a1=E.aW(a0,d)
j=L.UE[C.q.a5(j.a,5)]
d=E.aW(a0,d)
a8=g.jk(i)
A:{if(a8!=null){g=b4.a.c.b.b
g=E.aW(a8.b,g)
break A}g=new E.e(b4.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new D.Ef(new B.N(d,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(g,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.a6(!0,new D.Kr(a1,b3,36,j,b3,new F.ay("today-team-lead-"+i,h)),b3),b3,b3,b3,!1,b3,b3,b3,!1,b3,b3,b3))}a9=new A.VU(s,q,A3.ma)
s=b4.a.c.jv(H.iS)
b0=P.ll(new A.lNd(b4,u),b4.a.c.a.e.$0(),s,y.k)
s=new A.lO6()
b1=new F.cp(A.oEe(b4),b4.w)
b2=new F.cp(A.oEK(b4),b4.y)
q=b4.a.c.b.b
p=$.dp()
n=new E.e(q).gcs()[B.b5(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new E.e(q).hK(p)
q=b4.c
q.toString
q=D.c9(q)
if(q==null)q=$.c8()
j=b4.c
j.toString
j=D.c9(j)
if(j==null)j=$.c8()
j=B.d(n+m+p,b3,b3,b3,b3,b3,b3,b3,b3,b3,q.b.e.u(j.a.Q),b3,b3,b3,b3,b3)
q=new E.e(b4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
p=b4.c
p.toString
p=D.c9(p)
if(p==null)p=$.c8()
n=b4.c
n.toString
n=D.c9(n)
if(n==null)n=$.c8()
n=B.a([B.h(B.a([j,B.J(b3,b3,b3,B.d(q,b3,b3,b3,b3,b3,b3,b3,b3,b3,p.b.b.u(n.a.r),b3,b3,b3,b3,b3),!1,b3,b3,b3,b3,b3,!1,b3,!1,b3,b3,!0,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,C.o,b3)],r),C.v,b3,C.b,C.j,4,C.c)],r)
if(v)C.d.D(n,B.a([U.lT(b3,B.a([new U.fu(b3,b3,B.a([b1,C.an,b2],r))],y.S),A2.nZ,Q.dC,Q.fE),A.oDD(b4,l,a9,t.length!==0),G.D(B.a([G.R(s.$1(B.a([a3,a6],r)),1),G.R(b0,1)],r),C.v,b3,C.b,C.j,24,b3,b3)],r))
else C.d.D(n,B.a([b1,b2,B.iy(l,b4.x,b3,b3),a3,a9,b0,a6],r))
return s.$1(n)},
$S:10}
A.lN8.prototype={
$1(d){return d.y},
$S:z+2}
A.lN9.prototype={
$0(){return this.a.bw(H.d7)},
$S:0}
A.lNa.prototype={
$0(){return this.a.bw(H.fb)},
$S:0}
A.lNb.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lNd.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new E.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(D.ym(k,!1,k,k,k,!1,k,k,k,k,B.d(new E.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=F.a_(j.a.c.z.a[0],0,y.n),w=J.P(x.a),x=x.b,v=new F.a0(w,x),u=y.O,t=this.b,s=e.b;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Y())
q=r.b
p=q.a
switch(p[1].a){case 0:o=R.cW
break
case 1:o=AV.lI
break
case 2:o=Ar.zg
break
case 3:o=Bc.kD
break
default:o=k}n=j.a.c
n=new E.e(n.b.b).l5(q,n.cZ(p[3]))
m=j.a.c.b.b
l=E.aW(p[4],m)
p=p[0]
s.toString
p=new E.e(m).oW(p,s)
h.push(new D.Ef(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(l+t+B.jG(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c4(o,k,k,k,k,k,k,k,k,k,k,k,k,new F.ay("today-feed-lead-"+r.a,u)),k,k,k,!1,k,k,k,!1,k,k,k))}return new A.VU(i,h,Bi.pM)},
$S:z+33}
A.lO6.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lFQ.prototype={
$3$level(d,e,f){var x=f?Q.fE:Q.m7
return U.lT(null,B.a([new U.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nZ,Q.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:175}
A.lHU.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.lIh.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:r=v.b
q=r.a
p=v.a?new E.e(q.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new E.e(q.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
q=v.c
u=C.i.G(q,1,1.6)
t=r.c
t.toString
x=2
return B.ae(D.csq(new A.lIT(p,r,48*u,q,v.d,v.e,v.f),t,y.N),$async$$0)
case 2:s=e
if(r.c!=null&&s!=null){r=r.a.c
q=r.a
q.o3(s)
r.z=q.giU()
r.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lIT.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.BG(B.d(new E.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.lIs(d),!1,!1)],y.i),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.b8)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Ac.bV(E.aW(t.b,s.b.b),q,q,q,q,B.a([s.c7(t.d)],v),q,!0,t.a))}x=r.r
return D.bxj(m,Ac.qC(!0,j,q,new A.lIt(n,r.f,x),new A.lIu(n),q,q,new A.lIv(l,n),new A.lIw(x,n),l*k,q,new A.lIy(d),q,p),o)},
$S:z+1}
A.lIs.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lIy.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aR(x)
return null},
$S:z+34}
A.lIu.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bxO(e.a,!0,x,x,e.b,x,x,x,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,x,new A.lIj(e),Am.k4,!1,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,I.bg,x)},
$S:z+35}
A.lIj.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.lIt.prototype={
$1(d){var x=null
return new B.n(AO.aX,B.d(new E.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f.u(this.c.w),x,x,x,x,x),x)},
$S:27}
A.lIv.prototype={
$3(d,e,f){return new B.t(new B.C(0,1/0,this.a,1/0),new A.dlj(e.a,f.k(0,C.t),f.k(0,C.B),this.b.a.c.b.b===H.ao,null),null)},
$S:z+36}
A.lIw.prototype={
$3(d,e,f){var x=null,w=this.b.c
w.toString
w=D.c9(w)
if(w==null)w=$.c8()
return B.h(B.a([e,new G.at(1,C.R,new D.fE(D.kw(this.a,x,w.d.a.d),new B.n(B0.b1,f,x),C.C,x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:121}
A.lHi.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new E.e(t).of(s)
u=new E.e(u.a.c.b.b).oO(x)
t=w.e
t=w.d?t.Q:t.w
return new B.he(B.J(v,v,v,Ad.cK(C.F,B.d(x,M.ji,v,v,v,v,v,v,v,v,w.c.a.v9(t,Y.a6,44,1.1),v,C.U,v,v,v),A9.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lHV.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.aW(x.c.b,v)}else v=new E.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jh,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:355}
A.lHW.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lHX.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=D.Ks(!1,B.d(new E.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Av.G4,Ah.hI,s.gou())
s=u.b.length===0
x=s?t:u.c
w=D.la(B.d(new E.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.G0,!1,Ah.i1,x)
if(u.d)v=Af.tr(q,t,t,8,w,12)
else{s=s?t:u.c
v=D.Ks(!1,B.d(new E.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.G_,t,s)}s=e.d<1/0?C.a9:C.R
return B.h(B.a([new G.at(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,16,C.c)},
$S:16}
A.lKP.prototype={
$4(d,e,f,g){var x,w,v=null,u=this.a,t=u.dx,s=t.v(0,g)
s.toString
x=this.b.c
x.toString
x=D.c9(x)
s=D.eN(u,s,(x==null?$.c8():x).d.a.e)
x=this.c
w=t.v(0,g)
w.toString
w=B.d(e,v,v,v,v,v,v,v,v,v,x.r.u(u.jd(w)),v,v,v,v,v)
t=t.v(0,g)
t.toString
return new D.fE(s,new B.n(Ag.f5,B.J(v,v,v,B.h(B.a([w,Ad.cK(C.F,B.d(f,v,v,v,v,v,v,v,v,v,x.c.cE(u.jd(t),Y.a6),v,v,v,v,v),A9.aB)],y.p),C.k,v,C.cU,C.j,4,C.c),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,e+", "+f,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v),C.C,new F.ay("today-stat-"+d,y.O))},
$S:z+37}
A.lKB.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.S(d,C.z)
p=p==null?q:p.gR()
p=(p==null?C.x:p).a_(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).dL(w.gj7().length)
u=new E.e(x.a.c.b.b).aY(r.b)
w=x.a.c.b.b
t=new A.dm8(new E.e(w),r.c,e.b/p<260,q)
p=r.d
s=y.p
s=B.a([U.lT(q,B.a([new U.fu(q,q,B.a([p.$4("tasks",new E.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,K.ws),C.an,p.$4("hours",new E.e(x.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,K.yz)],s))],y.S),L.e4x,Q.dC,Q.fE)],s)
if(e.d<1/0)s.push(G.R(t,1))
else{p=B.S(d,C.z)
p=p==null?q:p.gR()
s.push(new B.u(q,132*C.i.G((p==null?C.x:p).a_(1),1,1.5),t,q))}return B.h(s,C.k,q,C.b,C.j,16,C.c)},
$S:16}
A.lGc.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.ihs.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.iy5.prototype={
$2(d,e){var x,w=null,v=this.b,u=D.kw(v,w,8),t=this.a,s=t.c
if(s<=0)v=Bh.eo
else{x=e.d
x=C.i.G(x*s,16,x)
v=D.eN(v,this.c,8)
v=new B.u(16,x,new D.fE(v.Is(t.d?w:0),w,C.C,w),w)}return new D.fE(u,new B.a7(AE.be,w,w,v,w),C.C,w)},
$S:z+38}
A.m0y.prototype={
$1(d){return new D.a32(d,null)},
$S:z+40}
A.m0g.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new E.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.bxj(B.a([new D.BG(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.m_U(d),!1,!1),new D.BG(B.d(new E.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.m_V(d),!1,!0),new D.BG(B.d(new E.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.m_W(d),!0,!1)],y.i),u,v)},
$S:z+1}
A.m_U.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m_V.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.m_W.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.m1e.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.lZS.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="maya",g="Fieldwork Studio",f=this.a,e=f.a.c
if(!e.f){x=B.b6(A8.aBz,i,i,i,i,i,i,i,i,i,i,i,i,i)
e=e.b.b
w=B.d(new E.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.al7(D.XN(D.alc(B.a([D.Ks(!1,B.d(new E.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,new A.lZx(f))],y.p),x,i,K.bs2,w),i,i,i),i,!1,!0,i)}v=B.a2(d,C.aa,y.w).w.a.a>=1024
e=B.a([],y.z)
for(x=F.a_(B.a([new B.v(f.w,O.aG),new B.v(f.x,O.bq),new B.v(f.y,O.bq),new B.v(f.z,O.aG)],y.aP),0,y.b),w=J.P(x.a),x=x.b,u=new F.a0(w,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,w.gF()):B.M(B.Y())
s=t.a
r=t.b
t=f.a.c.b.b
e.push(new D.a33(r.a,new E.e(t).gkh()[s].a,new E.e(t).gkh()[s].b,r.b))}x=f.a.c
w=x.CW
u=B.a([],y.m)
for(q=0;q<4;++q){t=H.bJ[q].a
p=A5.rq[t]
o=new E.e(f.a.c.b.b)
u.push(new D.XR(new B.c4(p,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.N([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),o.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}t=f.a.c
p=t.r
o=t.as
if(v)n=new F.a5(new A.lZy(f),i)
else{n=new E.e(t.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
n=new D.XV(A.lty(f),Z.el,n,i,i,K.b5J,i)}t=t.cZ(h)
m=B.d(f.a.c.cZ(h),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=f.a.c
k=l.b.b
j=B.d(new E.e(k).j(g,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",g),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
m=D.XT(B.a([D.ym(i,!1,i,new D.Kr(t,i,36,i,i,i),new A.lZz(f),!1,new E.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.cZ(h),!1,i,j,m,i,i,i)],y.p),i,i)
switch(f.a.c.r.a){case 0:t=A.oF3(f)
break
case 1:t=A.oBg(f)
break
case 2:t=A.oCf(f)
break
case 3:t=A.oC1(f)
break
default:t=i}return D.nuH(new D.bxz(t,u,p.a,new A.lZA(f),i,!1,new A.eec(v,i),n,m,o==null,i),x.gpH(),w,e)},
$S:135}
A.lZx.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(H.bj)
return null},
$S:0}
A.lZA.prototype={
$1(d){return this.a.bw(H.bJ[d])},
$S:2}
A.lZy.prototype={
$2(d,e){var x,w,v,u=null,t="Add entry",s="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",r="Eintrag hinzuf\xfcgen",q=D.c9(d)
if(q==null)q=$.c8()
x=q.c.V(C.ot).gdc()
w=this.a
x=At.Ao(d,new E.e(w.a.c.b.b).j(t,s,"\u8a18\u9332\u3092\u8ffd\u52a0",r),q.b.e.zz(D.pY(C.ag),C.ag))+20+8<=e.b-x?Z.el:u
v=A.lty(w)
return D.Ks(!1,B.d(new E.e(w.a.c.b.b).j(t,s,"\u8a18\u9332\u3092\u8ffd\u52a0",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x,u,v)},
$S:z+41}
A.lZz.prototype={
$0(){return this.a.bw(H.o4)},
$S:0}
A.kOA.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kOB(w),t=new A.kOC(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return D.nuh(q,new A.kOx(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kOy(u),new A.kOz(u),M.ia,s,"Stint")},
$S:z+42}
A.kOB.prototype={
$1(d){var x=this.a
return new A.cmD(x.gfw(),x.e)},
$S:7}
A.kOC.prototype={
$1(d){var x=this.a,w=D.o5Z(x.r,x.f,d)
if(x.c)return w.lD(Bm.i_)
return w},
$S:z+43}
A.kOy.prototype={
$1(d){return B.a([A.nlo(this.a)],y.ci)},
$S:153}
A.kOz.prototype={
$1(d){return A.nlo(this.a)},
$S:103}
A.kOx.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.x}else q=new B.c0(q)
q=r.oJ(!0,q)
r=this.a
x=B.az(y.c7,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kOv(r))}return new P.hn(s,B.hx(Bl.Dq(new AS.hw(x,e,t),new A.kOw(r)),q),t)},
$S:z+29}
A.kOw.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.i8()},
$S:0}
A.kOv.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.hl()},
$S:0}
A.mdm.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:131};(function installTearOffs(){var x=a._instance_0u
x(A.c0d.prototype,"giv","cf",4)
var w
x(w=A.brE.prototype,"gic","hl",3)
x(w,"gip","ed",4)
x(w,"gkT","i8",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.cyx,A.cz1,A.cyq,A.dmp,A.bpb,A.VU,A.dm8,A.drR,A.dlj,A.eec])
x(B.d8,[A.eTJ,A.eTG,A.iFM,A.iFN,A.iHX,A.iHY,A.iI_,A.iGk,A.iGl,A.iI0,A.iI1,A.iI2,A.iI4,A.iI6,A.iI7,A.ij3,A.iiS,A.iiD,A.iiE,A.kgB,A.lmE,A.lmD,A.lmb,A.llh,A.llg,A.lle,A.llf,A.lhg,A.ljS,A.lil,A.ljT,A.ljU,A.lii,A.ljV,A.lih,A.ljW,A.lig,A.lag,A.l9a,A.l9c,A.laF,A.lgt,A.ldV,A.lcr,A.lct,A.lcu,A.lcv,A.ldU,A.ld4,A.mcH,A.mcc,A.mcI,A.mca,A.lyy,A.lrK,A.lrJ,A.lyN,A.ltl,A.ltk,A.ly5,A.lxk,A.lvo,A.lvp,A.lvq,A.lvr,A.lvt,A.iNr,A.iNq,A.iNs,A.lN8,A.lO6,A.lFQ,A.lHU,A.lIT,A.lIy,A.lIj,A.lIt,A.lIv,A.lIw,A.lHi,A.lHV,A.lKP,A.m0y,A.m0g,A.lZA,A.kOB,A.kOC,A.kOy,A.kOz,A.mdm])
x(B.dV,[A.eTH,A.eTI,A.eR8,A.iFd,A.iFe,A.iKN,A.iKq,A.iIa,A.iI8,A.iiT,A.llX,A.llI,A.llc,A.lks,A.ljZ,A.lif,A.ldx,A.ld3,A.m4C,A.lye,A.lsu,A.lvs,A.lvu,A.iNM,A.lNN,A.lNd,A.lIu,A.lHW,A.lHX,A.lKB,A.ihs,A.iy5,A.lZS,A.lZy,A.kOA,A.kOx])
x(B.k,[A.c_W,A.aUb,A.bRq,A.cmD])
x(B.m,[A.c0d,A.c0G,A.brE,A.ee0])
x(B.dR,[A.iI3,A.iI5,A.iiZ,A.iiR,A.iil,A.iij,A.iik,A.lfO,A.lij,A.ljY,A.lah,A.lai,A.l9Q,A.laj,A.l9d,A.l8M,A.l9e,A.l9f,A.lh1,A.lgQ,A.lgh,A.lgu,A.lfu,A.lbI,A.lbH,A.lbG,A.lbF,A.ldy,A.ldz,A.mcb,A.lyz,A.lst,A.lsv,A.ltH,A.lt4,A.lu_,A.lxL,A.lxM,A.lv_,A.luZ,A.luX,A.luW,A.luV,A.iMV,A.iMW,A.iMU,A.lOM,A.lN9,A.lNa,A.lNb,A.lIh,A.lIs,A.lGc,A.m_U,A.m_V,A.m_W,A.m1e,A.lZx,A.lZz,A.kOw,A.kOv])
w(A.dat,B.nL)})()
B.cz(b.typeUniverse,JSON.parse('{"cyx":{"i":[],"b":[]},"cz1":{"i":[],"b":[]},"cyq":{"i":[],"b":[]},"c_W":{"k":[],"b":[]},"bpb":{"i":[],"b":[]},"aUb":{"k":[],"b":[]},"c0G":{"m":["aUb"]},"VU":{"i":[],"b":[]},"brE":{"m":["cmD"]},"bRq":{"k":[],"b":[]},"cmD":{"k":[],"b":[]},"c0d":{"m":["c_W"]},"dmp":{"i":[],"b":[]},"dat":{"X":[]},"dm8":{"i":[],"b":[]},"drR":{"i":[],"b":[]},"dlj":{"i":[],"b":[]},"eec":{"i":[],"b":[]},"ee0":{"m":["bRq"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eT"),D:x("Eg<en>"),x:x("Eg<A>"),j:x("ru<eT>"),E:x("ru<ef>"),R:x("ru<l>"),Y:x("ru<ek>"),F:x("ru<el>"),A:x("ru<r>"),k:x("aX"),I:x("e3"),U:x("o<Kt>"),u:x("o<Nl>"),m:x("o<XR>"),i:x("o<BG>"),V:x("o<Au>"),T:x("o<Eg<en>>"),f:x("o<Eg<A>>"),G:x("o<ru<eT>>"),Q:x("o<ru<ef>>"),Z:x("o<ru<l>>"),a:x("o<ru<ek>>"),d:x("o<ru<el>>"),K:x("o<ru<r>>"),g:x("o<Ro>"),o:x("o<No>"),z:x("o<a33>"),bT:x("o<f>"),am:x("o<fM>"),e:x("o<cG>"),c:x("o<dd>"),b8:x("o<bV>"),aP:x("o<+(dO<m<k>>,jv)>"),J:x("o<+label,run(l,~())>"),ci:x("o<d5<@>>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),L:x("o<bg?>"),r:x("al<fk>"),cl:x("al<m<k>>"),c1:x("al<c0G>"),t:x("al<brE>"),w:x("eU"),W:x("en"),aX:x("ew"),b:x("+(dO<m<k>>,jv)"),P:x("+id,name(l,+(l,l,l,l))"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),c7:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),b3:x("el"),v:x("lD<l>"),O:x("ay<l>"),cb:x("ay<l?>"),l:x("b"),C:x("V"),cE:x("aJ<f?>"),aY:x("aJ<aD?>"),ch:x("aUB"),y:x("A"),bk:x("r"),q:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
L.brp=new D.Rj(64,20,null)
L.UE=x([K.Bg,K.ws,K.yz,K.Bh,K.wt],B.L("o<ww>"))
L.cwU=new AX.wF(12)
L.e4x=new B.cl([1,L.cwU],B.L("cl<x,pj>"))
L.brT=new D.ala(null,24,null)
L.ekC=new B.n(A6.Kw,L.brT,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pg_","obo",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.nri(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["CoJ4MwRSqAGQbtSUv8GKAiED5fY="]=a.current})($__dart_deferred_initializers__);