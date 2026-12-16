((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ap,Aq,Ar,As,At,A={cxb:function cxb(d,e,f){this.c=d
this.d=e
this.a=f},cxG:function cxG(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.x=g
_.a=h},eSu:function eSu(d){this.a=d},eSr:function eSr(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},eSs:function eSs(d,e,f){this.a=d
this.b=e
this.c=f},eSt:function eSt(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},cx4:function cx4(d,e){this.f=d
this.a=e},ePU:function ePU(){},
nNa(d){var x,w,v,u,t,s=null,r=T.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new E.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(r).aW(q)
w=new E.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new E.e(d.a.c.b.b).aW(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=O.dS
break A}t=O.eR
break A}r=A.n7e(u,v?s:new E.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new E.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new E.e(x).aW(o)
u=new E.e(d.a.c.b.b).mF(o)
return B.a([r,A.n7e(s,s,new E.e(d.a.c.b.b).pX(n),w,s,x,u)],y.g)},
ovx(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new E.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new E.e(w).pg(x.gpy(),t)
x=A.n7e(u,u,new E.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nMQ(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=T.wc(d.a.c),s=d.a.c,r=s.b.b,q=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new E.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new E.e(r).gl9()
s=T.wd(s)
return B.h(B.a([D.aZF(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x),D.Xw(new D.bwQ(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nMw(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new E.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new E.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=D.c8(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c7():m).b.f,w,w,w,w,w))}else{o=new E.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=D.c8(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c7():m).b.f,w,w,w,w,w)
n=d.a.c
m=new E.e(n.b.b).j(v,u,t,s)
n=T.wa(n)
x=d.a.c
C.d.D(p,B.a([o,new D.bx4(n,m,new A.keT(d),new E.e(x.b.b).gl9(),T.wb(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([D.aZF(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),D.Xw(p,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
oyT(d){var x=null
return B4.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.lkR(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lkS(d),y.H)},
oyt(d){return new A.le0(d)},
nOK(d){var x
d.e.fJ(I.ds)
x=d.a.c
new A.lfu().$1(x.c)
x.W()},
oyF(d){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gjo(),j=J.hg(d.a.c.z.a[3])&&l.gne()
m=d.a.c
x=m.b.b
w=B.d(new E.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
v=y.p
u=D.aZM(B.a([D.FT(Al.v7,n,m.gdU(),n,new E.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")),d.giB()],v),n,w)
w=d.a.c.b.b
w=B.a([D.nsq(d.e,new E.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),new A.li5(d),new E.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")),new B.aI(new A.li6(d,l),n)],v)
if(l.gj_()>0){m=B.a([],v)
x=l.a
if(x!==M.fl)m.push(D.nsa(B.d(new E.e(d.a.c.b.b).tk(x),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.li7(d),!0))
for(x=l.d,x=x.gaO(x);x.B();){t=x.gF()
m.push(new D.akM(new B.N(d.a.c.c4(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.li8(d,t),n))}for(x=l.e,x=x.gaO(x);x.B();){t=x.gF()
m.push(new D.akM(new B.N(d.a.c.cW(t),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0,new A.li9(d,t),n))}w.push(Ak.i3(m,I.av,8,8))}if(d.a.c.e)w.push(A.oxn(d))
m=B.b6(j?Az.ze:V.FU,n,n,n,n,n,n,n,n,n,n,n,n,n)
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
if(j){s=A.oyt(d)
v.push(D.la(B.d(new E.e(d.a.c.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,s))}q=D.Xw(D.akX(v,m,x,K.Es,t),n,n,n)
m=d.a.c
if(m.y!==M.ep){x=B.aL(w,y.l)
x.push(d.jR(new A.lib(q)))
return D.n7c(A.akS(B.h(x,C.k,n,C.b,C.j,16,C.c),n,!1,!0,u),m.gdU())}m=d.c
m.toString
p=B.a2(m,n,y.w).w
m=p.a.a
if(m>=1024)o=32
else o=m>=600?24:16
m=d.a.c
return D.n7c(A.akS(new F.a5(new A.lic(o,p,w,k,q,d),n),n,!0,!1,u),m.gdU())},
oxn(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nOf(d,W.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,D.eS8(B.d(new E.e(m.b.b).om(W.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,K.Et),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=G.bc(I.K,B.a([m,D.FT(Ap.v6,p,x.gol(),p,new E.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"))],w),I.ax,C.y,I.K,8,8,p)
m=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],y.U)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.my(o)
q.D(0,r.d)
r=new W.lE(q,u).gaf(0)===0?p:s.b
v.push(new D.Kn(s.a,r,s.c,p))}return G.bc(I.fm,B.a([x,D.n74(!0,v,m)],w),I.ax,C.y,I.K,8,8,p)},
oxA(d,e){var x,w,v,u,t,s=null,r=e.a,q=y.N,p=B.cs([r],q),o=d.a.c
if(o.e)x=W.fI(o.d,q).a.k(0,r)
else{q=o.as
x=(q==null?s:q.b.a)===r}q=d.a.c
q=q.e?new B.a6(!0,new D.Xx(x,C.n,!1,s,s),s):new B.a6(!0,new D.Kl(q.cW(e.e),s,36,L.Uv[C.q.a5(C.d.eh(H.bT,new A.l8u(e)),5)],s,s),s)
o=d.a.c
w=B.d(E.aW(e.b,o.b.b),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=o.c4(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(o+u+new E.e(v).hH(e.f),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
o=d.a.c
u=o.e?x:s
t=D.yk(u,!1,s,q,new A.l8v(d,e),x,s,!1,s,v,w,s,s,s)
q=o.b.b
q=B.a([new D.Nj(B.d(e.y?new E.e(q).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new E.e(q).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),new A.l8w(d,p,e),B.b6(R.cW,s,s,s,s,s,s,s,s,s,s,s,s,s),!1),new D.Nj(B.d(new E.e(q).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),new A.l8x(d,p),B.b6(Aj.nj,s,s,s,s,s,s,s,s,s,s,s,s,s),!0)],y.o)
q=B.a([G.R(D.nsu(B.J(s,s,s,t,!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,x,s,s,s,s,s,s,s,s,C.o,s),q),1)],y.p)
if(!d.a.c.e)q.push(new B.n(As.os,A.oxL(d,p,r),s))
return G.C(q,C.h,s,C.b,C.j,0,s,s)},
nOf(d,e){var x,w,v,u,t=null,s=e.gf6(e)&&J.n8(d.a.c.z.a[3],new A.l7o(e)).cJ(0,new A.l7q()),r=d.a
if(s){x=r.c
w=new E.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new E.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b6(s?Ax.L2:R.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new D.Aq(x,new A.l7r(d,e,s),u,!1),new D.Aq(B.d(new E.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l7s(d,e),B.b6(Be.v3,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new D.Aq(B.d(new E.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l7t(d,e),B.b6(Aj.nj,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.V)},
oxL(d,e,f){var x=new E.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.nsk(!0,new A.l8T(d,f),A.nOf(d,e),x)},
bpD(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpD=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$bpD)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpD,w)},
nOy(d,e){return A.bpD(d,e,new A.lff(d,e))},
eiL(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$eiL=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.nj1(null,new A.leH(d),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eiL)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpD(d,e,new A.leI(d,e,u)),$async$eiL)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$eiL,w)},
l9A(d){return A.oxW(d)},
oxW(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$l9A=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.nj1(new A.lc7(u,d),new A.lc8(u,d),new E.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new E.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l9A)
case 2:return B.ap(null,w)}})
return B.aq($async$l9A,w)},
oyc(d){return new A.ldH(d)},
oEP(d){return new F.a5(new A.m2Q(d),null)},
nj1(d,e,f,g,h,i){if(B.a2(g,C.ab,y.w).w.a.a<600)return D.nmh(new A.maP(d,e,i),g,null,h,i)
return D.cr5(new A.maQ(d,h,e,f,i),g,i)},
ozS(d){var x,w,v,u,t=null,s=d.a.c.w,r=y.p,q=B.a([],r)
for(x=0;x<2;++x){w=Ae.eL[x]
v=new E.e(d.a.c.b.b)
q.push(new B.N([v.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),v.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][w.a],t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t))}u=D.n7g(new A.lwM(d),s.a,q)
q=B.d(new E.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
q=D.aZM(B.a([d.giB()],r),t,q)
r=d.c
r.toString
r=B.a2(r,C.ab,y.w).w
return A.akS(A.ngJ(d,d.jR(new A.lwN(u,d,s))),t,r.a.a>=1024,!0,q)},
nPd(d){var x=null,w=d.a.c,v=new E.e(w.b.b).qf(w.Q)
w=d.a.c.b.b
return G.C(B.a([D.FT(AB.FZ,x,new A.lqH(d),x,new E.e(w).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")),G.R(B.J(x,x,x,new B.a6(!0,new F.a5(new A.lqI(d,v),x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),1),D.FT(AC.TE,x,new A.lqJ(d),x,new E.e(w).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"))],y.p),C.h,x,C.b,C.j,8,x,x)},
ozg(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=a5.c
a4.toString
a4=D.c8(a4)
if(a4==null)a4=$.c7()
x=a5.a.c
w=x.Q
v=x.ml(w)
x=a5.c
x.toString
x=B.S(x,C.z)
x=x==null?a3:x.gR()
u=(x==null?C.w:x).Z(1)>=1.6
if(v.length===0)return D.Xw(D.akX(C.aC,AH.tx,a3,K.Es,B.d(new E.e(a5.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3)),a3,a3,a3)
x=a5.a.c.pt(w,a6)
t=y.p
s=B.a([],t)
for(r=a5.a.c.nj(w),q=r.length,p=y.am,a4=a4.a.w,o=0;o<r.length;r.length===q||(0,B.H)(r),++o){n=r[o]
m=new E.e(a5.a.c.b.b).ni(n)
if(u)l="\n"
else l=a5.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a5.a.c
k=new E.e(k.b.b).aW(k.hq(w)[B.b5(n)-1])
l=B.a([new B.bP(l+k,a3,a3,C.a2,a3,a3,a3,a3,a3,a3,new B.aD(!0,a4,a3,a3,a3,a3,a3,C.aF,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3))],p)
k=B.a([],t)
for(j=C.d.gaO(v),i=new B.mb(j,new A.lpX(n));i.B();){h=j.gF()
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
k.push(new D.FU(new B.N(e,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),new B.N(g+"\u2013"+d+a1+a0+a2,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),a3,f,a3,a3,!1,a3,a3,a3,!1,a3,a3,a3))}s.push(new D.a2G(new B.N(a3,new B.bP(m,l,a3,C.a2,a3,a3,a3,a3,a3,a3,a3),a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3),B.h(k,C.k,a3,C.b,C.j,0,C.c),a3,a3,n,a3))}return D.ns5(s,x,Bg.dF,!0,new A.lpY(a5,w),y.k)},
oA9(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.av(a0),B.aF(a0)+x,0,0,0,0)
w=d.a.c.hq(a0)
v=y.s
u=B.a([],v)
for(f=F.a_(e,0,f),t=J.O(f.a),f=f.b,s=new F.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new E.e(q).gcr()[B.b5(r.b)-1]+" "+new E.e(q).aW(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gR()
f=(f==null?C.w:f).Z(12)
t=d.a.c.b.b
s=new E.e(t).j(j,i,h,g)
t=C.d.aC(u,new E.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.cd[B.b5(o)-1]:new E.e(u).gcr()[B.b5(o)-1])}u=new E.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=F.a_(w,0,y.q),n=J.O(q.a),q=q.b,m=new F.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Z())
r.push(new N.cF(l.a,l.b/60))}u=B.a([new N.dd(u,r)],y.c)
r=new E.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,D.ns7(v,new A.lx0(d),180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lqY(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lqY=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.nj1(new A.lry(d,u),new A.lrz(d,u),new E.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new E.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lqY)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
D.n_b(t,new E.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$lqY,w)},
lrM(d){return new A.lrV(d)},
ozy(d){return new A.lsd(d)},
lvN(d){var x=0,w=B.ar(y.H),v
var $async$lvN=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(D.cr5(new A.lwj(d),v,y.y),$async$lvN)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fd(H.bj)}return B.ap(null,w)}})
return B.aq($async$lvN,w)},
ozE(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Fieldwork Studio",e="System",d="Anzeigedichte",a0="Standard",a1="Weekly target",a2="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a3="Wochenziel",a4=a8.a.c,a5=a4.b,a6=new A.lvy(),a7=B.d(new E.e(a5.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=a4.cW("maya")
x=B.d(a8.a.c.cW("maya"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
w=a8.a.c.b.b
x=D.yk(g,!1,g,new D.Kl(a4,g,36,g,g,g),g,!1,g,g,g,B.d(new E.e(w).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),x,g,g,g)
w=B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a4=y.p
v=D.XB(B.a([x,D.yk(g,!0,g,B6.G2,A.ozy(a8),!1,g,!1,g,g,w,g,g,g)],a4),g,a7)
a7=a8.a.c.b.b
w=B.d(new E.e(a7).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
a7=new E.e(a7).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild")
x=a5.a
u=B.a([],y.G)
for(t=y.j,s=0;s<3;++s){r=M.iw[s]
q=new E.e(a8.a.c.b.b)
u.push(new D.rt(r,new B.N([q.j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),q.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),q.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][r.a],g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}a7=a6.$1(D.aZG(u,a7,new A.ltC(a5),x,y.h))
x=a8.a.c.b.b
u=new E.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a5.d
if(t==null)t=0
q=y.A
x=B.a([new D.rt(0,B.d(new E.e(x).j(e,"\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0",e),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q)],y.K)
for(p=[1,1.5,2],s=0;s<3;++s){o=p[s]
n=new E.e(a8.a.c.b.b)
m=n.dI(C.i.a2(o*100))
l=m+"%"
x.push(new D.rt(o,new B.N(n.j(l,m+"\u066a",l,m+"\xa0%"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),q))}x=a6.$1(D.aZG(x,u,new A.ltD(a5),t,y.bk))
u=new E.e(a8.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
t=a5.b
q=B.a([],y.Q)
for(p=y.E,s=0;s<4;++s){k=H.i7[s]
q.push(new D.rt(k,new B.N(k.c,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),p))}u=a6.$1(D.aZG(q,u,new A.ltE(a5),t,y.aa))
t=a8.a.c.b.b
q=D.cx3(B.d(new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),!0)
p=a5.c
n=new E.e(t).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",d)
l=y.x
j=D.XB(B.a([a7,x,u,a6.$1(B.h(B.a([q,D.n7d(!0,new A.ltF(a5),B.a([new D.Ea(!1,B.d(new E.e(t).j(a0,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a0),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l),new D.Ea(!0,B.d(new E.e(t).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),l)],y.f),p,n,y.y)],a4),C.k,g,C.b,C.j,8,C.c))],a4),20,w)
w=a8.a.c.b.b
n=B.d(new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=a5.e
i=D.XB(B.a([a6.$1(D.nsp(new A.ltG(a8),5,60,5,new A.ltH(a5),new E.e(w).j(a1,a2,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a3),p/60))],a4),g,n)
n=a8.a.c.b.b
p=B.d(new E.e(n).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=D.XB(B.a([D.yk(g,!1,g,AJ.x8,g,!1,g,g,g,g,B.d(new E.e(n).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,g,g)],a4),g,p)
p=B.d(new E.e(a8.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
p=D.aZM(B.a([a8.giB()],a4),g,p)
a4=a8.c
a4.toString
a4=B.a2(a4,C.ab,y.w).w
return A.akS(A.ngJ(a8,new F.a5(new A.ltI(v,i,h,j),g)),g,a4.a.a>=1024,!0,p)},
nPS(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
oCG(d){var x=null,w=d.a.c.b.b,v=B.d(new E.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=D.aZM(B.a([D.FT(Bd.C5,x,d.gip(),x,new E.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")),new F.co(d.giB(),d.z)],y.p),x,v)
w=d.c
w.toString
w=B.a2(w,C.ab,y.w).w
return A.akS(A.ngJ(d,d.jR(new A.lN_(d))),x,w.a.a>=1024,!0,v)},
ngJ(d,e){var x,w,v,u=null,t=d.c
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
oBf(d,e,f,g){var x,w=null,v=new A.lE3(),u=v.$2(D.aZF(B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w),D.aZF(B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w)),t=d.c
t.toString
t=B.iy(e.aHY(t),d.x,w,w)
x=d.c
x.toString
return B.h(B.a([u,v.$3$level(t,f.aHY(x),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oBR(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=d.a.c,i=j.z.a[4],h=j.jk("maya")
j=i==null
x=!j&&h!=null
w=d.a.c.gj6()
v=B.aM(w).l("aU<1>")
u=B.aL(new B.aU(w,new A.lG7(i),v),v.l("b7.E"))
w=d.c
w.toString
w=D.c8(w)
t=(w==null?$.c7():w).a
w=d.c
w.toString
w=D.c8(w)
s=(w==null?$.c7():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?k:w.gR()
q=(w==null?C.w:w).Z(1)
w=new A.lFw(d,i,s,x,t)
v=d.c
v.toString
v=D.c8(v)
v=D.eL(t,k,(v==null?$.c7():v).d.a.e)
p=d.a.c.b.b===H.ao?1:1.5
o=C.i.G(q,1,1.35)
p=B.eB(B.b9(D.j1(k,x?D.eL(t,t.y,8):D.kx(t,k,8)),12*o,AS.ny),new B.p(0,p*q),!0)
o=d.a
o=x?new E.e(o.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new E.e(o.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=x?t.Q:t.w
m=y.p
n=G.C(B.a([p,new G.au(1,C.R,B.d(o,AU.m7,k,k,k,k,k,k,k,k,s.e.u(n),k,k,k,k,k),k)],m),C.h,k,C.b,C.j,8,k,k)
p=h==null?k:h.a
o=t.w
l=d.c
l.toString
l=N.bS(l)!==O.aa?C.ac:AP.iq
p=B.a([n,N.fn(new A.lG8(x,d,h,s),k,C.dt,l,new F.aw(p,y.cb),k,new B.k1(o,t.r),y.d1)],m)
if(x)p.push(B.d(d.a.c.c4(h.d)+A.nPS(d)+new E.e(d.a.c.b.b).on(i.a),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))
else{if(r!=null){n=r.a
n=n[1]===H.lc&&n[3]==="maya"}else n=!1
if(n){n=d.a.c
p.push(B.d(new E.e(n.b.b).l3(r,n.cW(r.a[3])),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))}else if(u.length===0)p.push(B.d(new E.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),k,k,k,k,k,k,k,k,k,s.f.u(o),k,k,k,k,k))}p=B.h(p,C.k,k,C.b,C.j,4,C.c)
o=d.a
if(j)j=w.$1(o.c.a.e.$0())
else{j=o.c.jw(C.eI)
j=P.lm(new A.lG9(w),d.a.c.a.e.$0(),j,y.k)}return new F.a5(new A.lGa(d,u,new A.lGv(x,d,q,u,s,t),x,new D.fE(v,new B.n(A6.Kt,B.h(B.a([p,j],m),C.k,k,C.cU,C.j,8,C.c),k),C.C,AR.lb)),M.iL)},
oCm(d){var x,w=$.dl(),v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0),u=d.a.c.jb(v),t=d.a.c.hq(v)
w=d.c
w.toString
w=D.c8(w)
if(w==null)w=$.c7()
x=d.c
x.toString
x=D.c8(x)
if(x==null)x=$.c7()
return new F.a5(new A.lIP(d,u,t,new A.lJ2(w.a,d,x.b)),null)},
oBt(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=d.a.c,m=n.z.a[4]
m=m==null?o:m.b
x=e.a
w=m===x
v=n.c4(e.d)
u=w?v+A.nPS(d)+new E.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):v
n=d.c
n.toString
n=D.c8(n)
t=(n==null?$.c7():n).a
n=y.O
m=d.a.c.b.b
s=e.b
r=B.d(E.aW(s,m),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=B.d(u,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=e.y
m=E.aW(s,m)
if(p)s=An.ep(o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,Ao.aS,o,new B.aH(B.dj(o,o,t.w,o,C.ki,o,o,o,o,o,o,o,o,o,o,o,o,!0,o,o,o,o,o,o,o,o),y.aY))
else s=w?An.ep(o,o,o,o,o,o,o,o,new B.aH(t.Q,y.cE),o,o,o,o,o,o,o,o,o,o,o,o,Ao.aS,o,o):o
return D.yk(p,!1,new F.aw("plan-"+x,n),new B.a6(!0,new D.Xx(p,C.n,!1,o,new F.aw("today-plan-lead-"+x,n)),o),new A.lEq(d,e),!1,m+", "+u,!1,s,q,r,o,o,o)},
mXJ(d){var x=0,w=B.ar(y.l),v
var $async$mXJ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(D.nZc(),$async$mXJ)
case 3:v=new A.bQu(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mXJ,w)},
njg(d){return AK.zF(new A.mbs(d),C.ac,null,C.ac,y.H)},
bZL:function bZL(d,e,f){this.c=d
this.d=e
this.a=f},
c_2:function c_2(){var _=this
_.e=_.d=$
_.c=_.a=null},
iDL:function iDL(d){this.a=d},
iDM:function iDM(d){this.a=d},
iEj:function iEj(d){this.a=d},
iEk:function iEk(d){this.a=d},
iJk:function iJk(d,e){this.a=d
this.b=e},
iIY:function iIY(d,e,f){this.a=d
this.b=e
this.c=f},
iGI:function iGI(d){this.a=d},
iGu:function iGu(d){this.a=d},
iGv:function iGv(d,e){this.a=d
this.b=e},
iGx:function iGx(d,e){this.a=d
this.b=e},
iGG:function iGG(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iES:function iES(d,e){this.a=d
this.b=e},
iET:function iET(d,e){this.a=d
this.b=e},
iGy:function iGy(d,e){this.a=d
this.b=e},
iGz:function iGz(d,e){this.a=d
this.b=e},
iGA:function iGA(d,e){this.a=d
this.b=e},
iGB:function iGB(d,e){this.a=d
this.b=e},
iGC:function iGC(d,e){this.a=d
this.b=e},
iGD:function iGD(d,e){this.a=d
this.b=e},
iGE:function iGE(d,e){this.a=d
this.b=e},
iGF:function iGF(d){this.a=d},
dlA:function dlA(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
ihy:function ihy(d,e){this.a=d
this.b=e},
ihD:function ihD(d,e){this.a=d
this.b=e},
ihs:function ihs(d,e){this.a=d
this.b=e},
ihr:function ihr(d,e){this.a=d
this.b=e},
ihq:function ihq(d,e){this.a=d
this.b=e},
ihc:function ihc(d,e){this.a=d
this.b=e},
igV:function igV(d,e){this.a=d
this.b=e},
ihd:function ihd(d,e,f){this.a=d
this.b=e
this.c=f},
igT:function igT(d){this.a=d},
igU:function igU(d,e){this.a=d
this.b=e},
keT:function keT(d){this.a=d},
lkS:function lkS(d){this.a=d},
lkR:function lkR(d){this.a=d},
lkp:function lkp(d){this.a=d},
lka:function lka(d){this.a=d},
ljW:function ljW(d){this.a=d},
ljv:function ljv(d){this.a=d},
lju:function lju(d,e){this.a=d
this.b=e},
ljs:function ljs(){},
ljq:function ljq(d,e){this.a=d
this.b=e},
liG:function liG(d,e){this.a=d
this.b=e},
ljt:function ljt(d){this.a=d},
le0:function le0(d){this.a=d},
lfu:function lfu(){},
li5:function li5(d){this.a=d},
lgz:function lgz(d){this.a=d},
li6:function li6(d,e){this.a=d
this.b=e},
lgx:function lgx(d){this.a=d},
li7:function li7(d){this.a=d},
lgw:function lgw(){},
li8:function li8(d,e){this.a=d
this.b=e},
lgv:function lgv(d){this.a=d},
li9:function li9(d,e){this.a=d
this.b=e},
lgu:function lgu(d){this.a=d},
lib:function lib(d){this.a=d},
lic:function lic(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lgt:function lgt(d,e){this.a=d
this.b=e},
l8u:function l8u(d){this.a=d},
l8v:function l8v(d,e){this.a=d
this.b=e},
l8w:function l8w(d,e,f){this.a=d
this.b=e
this.c=f},
l83:function l83(d,e,f){this.a=d
this.b=e
this.c=f},
l8x:function l8x(d,e){this.a=d
this.b=e},
l7o:function l7o(d){this.a=d},
l7q:function l7q(){},
l7r:function l7r(d,e,f){this.a=d
this.b=e
this.c=f},
l7_:function l7_(d,e,f){this.a=d
this.b=e
this.c=f},
l7s:function l7s(d,e){this.a=d
this.b=e},
l7t:function l7t(d,e){this.a=d
this.b=e},
l8T:function l8T(d,e){this.a=d
this.b=e},
lff:function lff(d,e){this.a=d
this.b=e},
lf3:function lf3(d,e){this.a=d
this.b=e},
leH:function leH(d){this.a=d},
lev:function lev(d,e){this.a=d
this.b=e},
leI:function leI(d,e,f){this.a=d
this.b=e
this.c=f},
ldH:function ldH(d){this.a=d},
lc8:function lc8(d,e){this.a=d
this.b=e},
lbL:function lbL(d,e){this.a=d
this.b=e},
lbh:function lbh(d,e,f){this.a=d
this.b=e
this.c=f},
laF:function laF(d,e){this.a=d
this.b=e},
l9W:function l9W(d,e){this.a=d
this.b=e},
laH:function laH(d,e){this.a=d
this.b=e},
l9V:function l9V(d,e){this.a=d
this.b=e},
laI:function laI(d,e){this.a=d
this.b=e},
l9U:function l9U(d,e){this.a=d
this.b=e},
laJ:function laJ(d,e){this.a=d
this.b=e},
l9T:function l9T(d,e){this.a=d
this.b=e},
lc7:function lc7(d,e){this.a=d
this.b=e},
lbM:function lbM(d,e){this.a=d
this.b=e},
lbN:function lbN(d,e,f){this.a=d
this.b=e
this.c=f},
lbi:function lbi(d){this.a=d},
m2Q:function m2Q(d){this.a=d},
boI:function boI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
d9H:function d9H(d,e,f,g){var _=this
_.b=d
_.c=e
_.d=f
_.a=g},
maP:function maP(d,e,f){this.a=d
this.b=e
this.c=f},
mak:function mak(d,e){this.a=d
this.b=e},
maQ:function maQ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mai:function mai(d,e){this.a=d
this.b=e},
maj:function maj(d){this.a=d},
lwM:function lwM(d){this.a=d},
lwN:function lwN(d,e,f){this.a=d
this.b=e
this.c=f},
lws:function lws(d,e,f){this.a=d
this.b=e
this.c=f},
lqH:function lqH(d){this.a=d},
lqI:function lqI(d,e){this.a=d
this.b=e},
lqJ:function lqJ(d){this.a=d},
lpY:function lpY(d,e){this.a=d
this.b=e},
lpX:function lpX(d){this.a=d},
lx0:function lx0(d){this.a=d},
lrV:function lrV(d){this.a=d},
lrz:function lrz(d,e){this.a=d
this.b=e},
lry:function lry(d,e){this.a=d
this.b=e},
lri:function lri(d,e){this.a=d
this.b=e},
lsd:function lsd(d){this.a=d},
lwj:function lwj(d){this.a=d},
lvZ:function lvZ(d){this.a=d},
lw_:function lw_(d){this.a=d},
lvy:function lvy(){},
ltC:function ltC(d){this.a=d},
ltd:function ltd(d,e){this.a=d
this.b=e},
ltD:function ltD(d){this.a=d},
ltc:function ltc(d,e){this.a=d
this.b=e},
ltE:function ltE(d){this.a=d},
lta:function lta(d,e){this.a=d
this.b=e},
ltF:function ltF(d){this.a=d},
lt9:function lt9(d,e){this.a=d
this.b=e},
ltG:function ltG(d){this.a=d},
ltH:function ltH(d){this.a=d},
lt8:function lt8(d,e){this.a=d
this.b=e},
ltI:function ltI(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
aTK:function aTK(d,e){this.c=d
this.a=e},
c_v:function c_v(){this.d=$
this.c=this.a=null},
iMj:function iMj(d){this.a=d},
iLZ:function iLZ(d){this.a=d},
iLs:function iLs(d,e){this.a=d
this.b=e},
iLY:function iLY(d){this.a=d},
iLt:function iLt(d,e){this.a=d
this.b=e},
iM_:function iM_(d){this.a=d},
iLr:function iLr(d,e){this.a=d
this.b=e},
lN_:function lN_(d){this.a=d},
lM0:function lM0(d){this.a=d},
lLm:function lLm(){},
lLn:function lLn(d){this.a=d},
lLo:function lLo(d){this.a=d},
lLp:function lLp(d,e){this.a=d
this.b=e},
lLr:function lLr(d,e){this.a=d
this.b=e},
lMk:function lMk(){},
lE3:function lE3(){},
lG7:function lG7(d){this.a=d},
lGv:function lGv(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lH6:function lH6(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lGG:function lGG(d){this.a=d},
lGM:function lGM(d){this.a=d},
lGI:function lGI(d){this.a=d},
lGx:function lGx(d){this.a=d},
lGH:function lGH(d,e,f){this.a=d
this.b=e
this.c=f},
lGJ:function lGJ(d,e){this.a=d
this.b=e},
lGK:function lGK(d,e){this.a=d
this.b=e},
lFw:function lFw(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lG8:function lG8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lG9:function lG9(d){this.a=d},
lGa:function lGa(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJ2:function lJ2(d,e,f){this.a=d
this.b=e
this.c=f},
lIP:function lIP(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lEq:function lEq(d,e){this.a=d
this.b=e},
VJ:function VJ(d,e,f){this.c=d
this.d=e
this.a=f},
dlj:function dlj(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ig1:function ig1(){},
dr1:function dr1(d,e,f){this.c=d
this.d=e
this.a=f},
iwE:function iwE(d,e,f){this.a=d
this.b=e
this.c=f},
dkv:function dkv(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
bra:function bra(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZM:function lZM(){},
lZu:function lZu(d){this.a=d},
lZ7:function lZ7(d){this.a=d},
lZ8:function lZ8(d){this.a=d},
lZ9:function lZ9(d){this.a=d},
m_s:function m_s(d,e){this.a=d
this.b=e},
lY5:function lY5(d){this.a=d},
lXL:function lXL(d){this.a=d},
lXO:function lXO(d){this.a=d},
lXM:function lXM(d){this.a=d},
lXN:function lXN(d){this.a=d},
edf:function edf(d,e){this.c=d
this.a=e},
bQu:function bQu(d,e){this.c=d
this.a=e},
ed3:function ed3(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kMO:function kMO(d){this.a=d},
kMP:function kMP(d){this.a=d},
kMQ:function kMQ(d){this.a=d},
kMM:function kMM(d){this.a=d},
kMN:function kMN(d){this.a=d},
kML:function kML(d,e){this.a=d
this.b=e},
kMK:function kMK(d){this.a=d},
kMJ:function kMJ(d){this.a=d},
mbs:function mbs(d){this.a=d},
clk:function clk(d,e){this.c=d
this.a=e},
akS(d,e,f,g,h){return new D.Rg(d,h,e,g,f,null)},
n7e(d,e,f,g,h,i,j){return new D.Ri(g,i,j,d,h,!0,e,null,null,f,null)}},L,D,K,Au,Y,F,R,A4,A5,A6,A7,Av,V,Aw,Ax,Ay,Az,AA,A8,AB,AC,AD,AE,AF,AG,AH,W,AI,Z,AJ,A9,AK,A_,AL,E,P,AM,X,M,S,A0,Aa,AN,Ab,H,AO,AP,Ac,Ad,AQ,T,Ae,Af,A1,AR,Ag,AS,AT,AU,Ah,AV,N,AW,U,Q,AX,AY,AZ,B_,B0,B1,Ai,Aj,Ak,B2,O,G,I,B3,B4,B5,B6,B7,B8,B9,Ba,Bb,Bc,Al,Bd,Am,Be,Bf,Bg,Bh,A2,A3,Bi,Bj,Bk,Bl,Bm,An,Ao
J=c[1]
B=c[0]
C=c[2]
Ap=c[1052]
Aq=c[1053]
Ar=c[1055]
As=c[582]
At=c[168]
A=a.updateHolder(c[35],A)
L=c[1061]
D=c[61]
K=c[640]
Au=c[1064]
Y=c[371]
F=c[361]
R=c[614]
A4=c[1070]
A5=c[1063]
A6=c[1072]
A7=c[1062]
Av=c[1071]
V=c[1068]
Aw=c[946]
Ax=c[1074]
Ay=c[1069]
Az=c[1073]
AA=c[1060]
A8=c[1067]
AB=c[1075]
AC=c[1076]
AD=c[909]
AE=c[408]
AF=c[792]
AG=c[1066]
AH=c[1077]
W=c[360]
AI=c[1025]
Z=c[419]
AJ=c[738]
A9=c[598]
AK=c[354]
A_=c[393]
AL=c[1065]
E=c[245]
P=c[240]
AM=c[185]
X=c[306]
M=c[989]
S=c[192]
A0=c[279]
Aa=c[452]
AN=c[221]
Ab=c[331]
H=c[986]
AO=c[517]
AP=c[651]
Ac=c[352]
Ad=c[456]
AQ=c[340]
T=c[220]
Ae=c[992]
Af=c[178]
A1=c[210]
AR=c[1021]
Ag=c[692]
AS=c[1018]
AT=c[355]
AU=c[1019]
Ah=c[1020]
AV=c[749]
N=c[347]
AW=c[171]
U=c[330]
Q=c[372]
AX=c[217]
AY=c[1017]
AZ=c[995]
B_=c[994]
B0=c[384]
B1=c[996]
Ai=c[254]
Aj=c[894]
Ak=c[308]
B2=c[209]
O=c[364]
G=c[359]
I=c[381]
B3=c[275]
B4=c[236]
B5=c[228]
B6=c[1016]
B7=c[201]
B8=c[1005]
B9=c[1006]
Ba=c[320]
Bb=c[162]
Bc=c[1030]
Al=c[1022]
Bd=c[1023]
Am=c[499]
Be=c[1035]
Bf=c[1028]
Bg=c[637]
Bh=c[539]
A2=c[1038]
A3=c[1039]
Bi=c[1040]
Bj=c[218]
Bk=c[163]
Bl=c[173]
Bm=c[1000]
An=c[311]
Ao=c[383]
A.cxb.prototype={
h(d){var x,w,v,u,t,s,r,q=null,p=D.c8(d)
if(p==null)p=$.c7()
x=p.a
w=new X.w(B.a([null,p.cz],y.L),C.n)
v=w.gO()
u=v==null?q:v
if(u==null){v=x.dx.v(0,this.d)
v.toString
u=v}t=D.Ni(w,36)
v=D.hJ(D.eL(x,u,t*0.36),p,w,A9.aq,q)
s=w.gaq()
if(s==null)s=t*0.5
r=w.gP()
if(r==null)r=x.jd(u)
return B.b9(new D.fE(v,B.Q(B.bs(this.c,new B.ba(s,q,q,q,q,r,q,q,q)),q,q),C.C,q),t,q)}}
A.cxG.prototype={
h(d){var x,w,v,u,t,s,r=this,q=null,p=D.c8(d)
if(p==null)p=$.c7()
x=p.a
w=new A.eSu(p)
v=B.S(d,C.z)
v=v==null?q:v.gR()
u=Math.max(0,w.$1(v==null?C.w:v)-w.$1(C.w))
w=p.c
w=Math.max(16,48+w.b*w.c)
t=w+u
s=new X.w(B.a([null,p.aI],y.L),C.n).gH()
v=r.e
return D.akN(AQ.pw(q,!1,new A.eSr(r,p,t,!0,x),new A.eSs(p,s,x),q,r.d,q,new A.eSt(!0,t,w-12+u,x,p,s),v,!1,r.c),!0,q,q,r.x,q,q,q,q,v)}}
A.cx4.prototype={
h(d){var x,w,v,u,t,s,r=null,q=D.c8(d)
if(q==null)q=$.c7()
x=B.a([null,q.cN],y.L)
w=B.ag(y.C)
w.E(0,A_.ae)
v=new X.w(x,w)
u=q.b.f.I(v.gH())
t=v.V(d.q(y.I).w)
if(t==null)t=new B.af(16,8,16,0)
s=B.d(this.f,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(s!=null)return new B.n(t,B.J(r,r,r,D.of(s,u.u(q.a.ax),new A.ePU(),r,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),r)
return C.an}}
A.bZL.prototype={
p(){return new A.c_2()}}
A.c_2.prototype={
gec(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.b,w)
v=this.d=new G.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=E.aW(x.as.b.c,w)
v=this.e=new G.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.gec(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ci5(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return D.Xw(D.akX(C.aC,AA.x9,v,K.Es,B.d(new E.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)),v,v,v)
u=w.c
u.toString
x=D.c8(u)
if(x==null)x=$.c7()
u=w.a
return new P.qI(u.c.a.c,u.d,new A.iDL(x),new A.iDM(w),M.lt,v)},
b5H(){return new B2.t6(new A.iEj(this),new A.iEk(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJk(this,d),null,this.a.c.a.c,null)}}
A.dlA.prototype={
h(d){var x=this,w=null
return D.yk(w,!1,w,w,new A.ihy(x,d),!1,w,w,w,w,B.d(x.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w,x.c.fN(x.e))}}
A.boI.prototype={
h(d){var x,w,v,u,t=null,s=D.c8(d),r=(s==null?$.c7():s).a
s=this.c
x=this.d
w=s?0:-72
v=x?0:-72
u=D.c8(d)
w=B.dG(v,new D.fE(D.eL(r,t,(u==null?$.c7():u).d.a.e),t,C.C,t),t,t,0,0,w,t)
v=y.p
u=B.a([],v)
if(!s)u.push(L.bqR)
u.push(this.e)
return B.e7(new B.ac(C.N,t,C.a0,C.C,B.a([w,B.bs(B.h(u,C.k,t,C.b,C.f,0,C.c),new B.ba(t,t,t,t,t,r.w,t,t,t))],v),t),C.m,new A.d9H(s,x,72,t))}}
A.d9H.prototype={
jx(d){var x=this.d,w=-x,v=this.b?w:0,u=d.b
if(this.c)u+=x
return new B.y(w,v,d.a+x,u)},
k_(d){return d.b!==this.b||d.c!==this.c||d.d!==this.d}}
A.aTK.prototype={
p(){return new A.c_v()}}
A.c_v.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dl()
v=P.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bv(new A.iMj(this),null,this.gc_(),null)}}
A.VJ.prototype={
aHY(d){var x,w,v,u,t,s,r,q,p,o,n=D.c8(d)
if(n==null)n=$.c7()
x=this.d
w=B.hQ(x)
v=w instanceof D.FU&&w.e!=null?64:20
u=D.c8(d)
if(u==null)u=$.c7()
u=D.eL(n.a,null,u.d.a.e)
t=y.p
s=B.a([],t)
for(x=F.a_(x,0,y.l),r=J.O(x.a),x=x.b,q=new F.a0(r,x);q.B();){p=q.c
p=p>=0?new B.v(x+p,r.gF()):B.M(B.Z())
o=B.a([],t)
if(p.a>0)o.push(new D.Rd(v,20,null))
o.push(p.b)
C.d.D(s,o)}return new D.fE(u,B.h(s,C.k,null,C.b,C.f,0,C.c),C.C,this.a)},
h(d){var x=null
return D.XB(this.d,x,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))}}
A.dlj.prototype={
h(b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8=null,a9=D.c8(b0)
if(a9==null)a9=$.c7()
x=a9.a
w=$.dl()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.ig1())
s=t<=0?60:C.i.a2(N.Tq(1,!0,t/60,0,0,2).d*60)
r=D.c8(b0)
r=D.eL(x,a8,(r==null?$.c7():r).d.a.e)
q=this.c
p=a9.b.r
o=x.w
n=B.d(q.aW(s),a8,a8,a8,a8,a8,a8,a8,a8,a8,p.u(o),a8,a8,a8,a8,a8)
m=y.p
l=B.a([],m)
for(u=F.a_(u,0,y.q),k=J.O(u.a),u=u.b,j=new F.a0(k,u),i=y.O,h=this.e,g=x.r,f=q.a===H.ao,e=w.a,d=w.b,w=w.c;j.B();){a0=j.c
a0=a0>=0?new B.v(u+a0,k.gF()):B.M(B.Z())
a1=a0.a
a2=a0.b
a0=B.U(B.an(v),B.av(v),B.aF(v)+a1,0,0,0,0)
a0=q.gcr()[B.b5(a0)-1]
a3=q.aW(a2)
a4=""+a1
a5=B.U(B.an(v),B.av(v),B.aF(v)+a1,0,0,0,0)
a5=a5.a===e&&a5.b===d&&a5.c===w
if(h){a6=B.U(B.an(v),B.av(v),B.aF(v)+a1,0,0,0,0)
a6=(f?H.cd[B.b5(a6)-1]:q.gcr()[B.b5(a6)-1])[0]}else{a6=B.U(B.an(v),B.av(v),B.aF(v)+a1,0,0,0,0)
a6=f?H.cd[B.b5(a6)-1]:q.gcr()[B.b5(a6)-1]}a7=B.U(B.an(v),B.av(v),B.aF(v)+a1,0,0,0,0)
a4=B.h(B.a([new G.bn(1,C.a8,new A.dr1(a2/s,a5,new F.aw("today-day-slot-"+a4,i)),a8),new B.N(a6,a8,p.u(a7.a===e&&a7.b===d&&a7.c===w?g:o),a8,a8,a8,a8,a8,a8,a8,1,a8,a8,a8,a8,a8,new F.aw("today-day-label-"+a4,i))],m),C.h,a8,C.b,C.j,6,C.c)
l.push(new G.bn(1,C.a8,new B.dh(new B.fZ(a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a0+", "+a3,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,a8,C.o,a8,a8,a8,a8),!1,!1,a8,!0,!1,a4,a8),a8))}return new D.fE(r,new B.n(Ag.f3,B.h(B.a([n,G.R(G.C(l,C.k,A2.AG,C.b,C.j,0,a8,a8),1)],m),C.k,a8,C.b,C.j,4,C.c),a8),C.C,M.iM)}}
A.dr1.prototype={
h(d){var x=null,w=D.c8(d),v=(w==null?$.c7():w).a
return B.Q(new B.u(16,x,new F.a5(new A.iwE(this,v,this.d?v.Q:AW.rK(v.y,B.a([v.f],y.bT),3.1)),x),x),x,x)}}
A.dkv.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=D.c8(d)
if(q==null)q=$.c7()
x=q.a
w=s.d
v=w||s.e?D.cqv(x):x.f
u=D.c8(d)
v=D.eL(x,v,(u==null?$.c7():u).d.a.d-4).jJ(0.25)
t=v.cuC(w?0.25:0,0)
v=B.a([G.R(B.d(s.c,r,r,r,r,r,r,r,r,r,q.b.d.u(x.r),r,r,r,r,r),1)],y.p)
if(w){w=s.f?A7.aBH:A7.aBl
v.push(B.b6(w,r,r,x.Q,r,r,r,r,r,r,r,16,r,r))}return D.j1(new B.n(C.dD,G.C(v,C.h,r,C.b,C.j,8,r,r),r),t)}}
A.bra.prototype={
gfi(){var x=this.d
return x===$?this.d=AM.zI(new A.lZM()):x},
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
return B.ae(D.cr5(new A.lZu(r),p,y.y),$async$cH)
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
bv(d){return this.bma(d)},
bma(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cGB(d)},
cGB(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===H.d7){w=w.as
w=(w==null?null:w.ghS())===!0&&x.a.c.jz()}else w=v
else w=v
else w=v
if(w){AN.wp()
w=x.gfi()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
D.n_b(w,new E.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fd(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
i5(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=new E.e(n.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.u)
for(v=0;v<4;++v){u=H.bJ[v]
t=new E.e(p.a.c.b.b)
s=u.a
w.push(new D.Ng([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][s],new A.m_s(p,u),new B.c4(A5.rq[s],o,o,o,o,o,o,o,o,o,o,o,o,o),o))}t=new E.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
s=B.b6(R.fG,o,o,o,o,o,o,o,o,o,o,o,o,o)
w.push(new D.Ng(t,A.lrM(p),s,o))
w.push(new D.Ng(new E.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.gip(),B.b6(AY.ow,o,o,o,o,o,o,o,o,o,o,o,o,o),o))
t=p.a.c
if(t.as!=null){t=new E.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=B.b6(R.cW,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=p.c
r.toString
q=S.et()
w.push(new D.Ng(t,p.gi9(),s,A0.id(r,new B.cG(C.cT,!S.et(),!1,!1,q,C.aO),!0)))}D.o3i(x,w,n)},
giB(){var x,w=new E.e(this.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),v=this.c
v.toString
x=S.et()
return D.FT(Am.k3,null,this.gkT(),null,w+"  "+A0.id(v,new B.cG(C.f8,!S.et(),!1,!1,x,C.aO),!0))},
jR(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=B.b6(Au.FV,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=r.b.b
v=B.d(new E.e(w).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=B.d(new E.e(w).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=this.c
u.toString
v=D.Xw(D.akX(B.a([D.la(B.d(N.T(u).ghP(),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),Al.v7,!1,s,r.gdU())],y.p),x,w,K.akE,v),s,s,s)
r=v
break
case 0:r=new E.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(t=0;t<4;++t)x.push(L.ejO)
r=B.J(s,s,s,D.XB(x,s,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bv(new A.lY5(this),null,this.a.c,null)}}
A.edf.prototype={
h(d){var x,w,v=null,u="Stint",t=D.c8(d)
if(t==null)t=$.c7()
x=t.a
w=B.b9(new D.fE(D.eL(x,x.y,18),B.Q(B.b6(B9.r7,v,v,x.z,v,v,v,v,v,v,v,19,v,v),v,v),C.C,v),36,v)
if(!this.c)return B.J(v,v,v,w,!1,v,v,v,v,v,!1,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)
return B.J(v,v,v,G.C(B.a([w,new G.au(1,C.R,B.d(u,v,v,v,v,v,v,v,v,v,t.b.c.u(x.r),v,v,v,v,v),v)],y.p),C.h,v,C.b,C.j,12,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,!0,v,v,v,v,v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v)}}
A.bQu.prototype={
p(){return new A.ed3(new B.al(null,y.t))}}
A.ed3.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=P.uy(x,v.a.c,$.o99())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.kMO(this),null,this.gfw().b,null)}}
A.clk.prototype={
p(){var x=null,w=y.cl
return new A.bra(new G.cC(I.bv,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["~(k0)","a2F(c)","A(ha)","~()","bX<~>()","eH(c,D)","a5()","LX(c)","Ap(c)","b8(c,cC,~()?)","a5(c,b?)","ka<l>(c,D)","akQ<~>(b(c))","Rg(c)","k9<a8?>(c,b?)","ji(c,jt)","aZt()","yo(c,D)","boI(c,x)","akP(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","XD(c,~(),A)","aZA(c)","fg(c)","~(el)","~(ek)","hu(c,D)","hu(c)","~(en)","aTK(c)","ho(c,b?)","~(ef)","l(r,ff)","~(ew?)","VJ(c,iF<aX>)","~(bV)","akY(c,e0)","t(c,bV,Y<V>)","b(l,l,l,wu)","fE(c,D)","~(ew)","a2L(b)","Ap(c,D)","akK(c,b?)","HW(dB)","~(eS)"])
A.eSu.prototype={
$1(d){var x=null,w=B.cx(x,x,x,x,B.bd(x,x,x,x,x,x,x,x,x,this.a.b.d,"0"),C.W,C.U,x,d,C.Q),v=w.ko().gaV()
w.m()
return v},
$S:526}
A.eSr.prototype={
$3(d,e,f){var x,w,v,u=this,t=null,s=u.b,r=B.a([null,s.aI],y.L),q=y.C,p=B.aR(e,q),o=u.a.x==null
if(o)x=N.cb(d)
else x=!0
if(x)p.E(0,A_.ae)
w=new X.w(r,p)
r=D.q6(w,B.dm(u.c,t))
p=e.k(0,C.G)
q=B.aR(e,q)
if(o)o=N.cb(d)
else o=!0
if(o)q.E(0,A_.ae)
o=w.gO()
s=D.hJ(D.Qj(s,q,w.gad(),o,t),s,w,A9.aq,t)
o=w.V(d.q(y.I).w)
q=o==null?C.cO:o
o=G.R(new B.a7(C.F,t,t,f,t),1)
x=w.gaq()
if(x==null)x=18
v=u.e
return new B.t(r,new D.XF(s,!p,new B.n(q,G.C(B.a([o,Aa.aD,D.pW(d,AL.ex,u.d?v.w:v.x,x),Aa.aD],y.p),C.h,t,C.b,C.j,0,t,t),t),t),t)},
$S:343}
A.eSs.prototype={
$2(d,e){var x=null
return B.d(e,x,x,x,x,x,x,x,x,x,this.a.b.d.I(this.b).u(this.c.w),x,x,x,x,x)},
$S:59}
A.eSt.prototype={
$2(d,e){var x=this,w=null,v=e.d.k(0,C.t),u=x.a,t=u?C.b4:C.a2,s=N.bi(d),r=x.d,q=v?D.niQ(r,C.n,w).l1(10):D.eL(r,w,10).jJ(0.25).bdD(r.d.C(0),0,0,0),p=x.e.b.d.I(x.f)
if(!u)u=r.x
else u=e.c?r.w:r.r
return B.bZ(new B.t(new B.D(s.a.a,1/0,0,1/0),new B.u(w,x.b,B.Q(new B.u(w,x.c,D.j1(new B.n(C.cH,B.Q(B.d(e.b,w,w,w,w,w,w,w,w,w,p.cC(u,Y.a5),w,w,w,w,w),w,1),w),q),w),w,1),w),w),t,w,w,w,w,w,!0)},
$S:z+15}
A.ePU.prototype={
$2(d,e){var x=null
return B.d(d,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x)},
$S:26}
A.iDL.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.e.u(w.a.w),C.a1,x,x,x,x)},
$S:59}
A.iDM.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=E.aW(t[5],u)
x=t[2]
w=x==="maya"?O.cf:O.eZ
x=v.cW(x)
v=t[0]
return D.odF(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.iEj.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEk.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return G.C(B.a([G.R(D.bxh(e,!0,x,x,x,x,x,x,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,x,x,x,!1,new E.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,I.bg,x),1),D.FT(AI.qc,x,f,x,new E.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+9}
A.iJk.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iIY(x,v,this.b),null,v,null)},
$S:11}
A.iIY.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Estimate (minutes)",f="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",e="Sch\xe4tzung (Minuten)",d="Priority",a0="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a1="Priorit\xe4t",a2=this.a,a3=this.b,a4=a2.a.c.a.c.jG(a3.b.a),a5=a2.a.c.a.c.x===H.h7,a6=B.a2(this.c,C.ab,y.w).w.a.a>=600,a7=a3.b,a8=a3.c?a3.jl(new E.e(a2.a.c.a.c.b.b)):C.dE,a9=a2.a,b0=a9.c,b1=D.aZM(C.aC,a2.giv(),B.d(new E.e(b0.a.c.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h))
if(a5){b0=a6?h:a2.b5H()
x=b0
b0=a9
a9=x}else{a9=b0.c
a9.toString
b0=S.et()
b0=A0.id(a9,new B.cG(C.cT,!S.et(),!1,!1,b0,C.aO),!0)
a9=a3.ghS()?a2.a.c.gi9():h
w=a2.a
b0=D.n7i(D.Km(!1,B.d(new E.e(w.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),AG.pk,h,a9),b0)
a9=b0
b0=w}b0=b0.c.a.c
w=b0.x
b0=b0.b.b
v=y.p
b0=B.a([D.n7g(new A.iGu(a2),w.a,B.a([B.d(new E.e(b0).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new E.e(b0).pH(a4.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],v))],v)
if(a5){a3=B.a([a2.ci5()],v)
if(a6)a3.push(a2.b5H())
C.d.D(b0,a3)}else{w=D.eS8(B.d(a7.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.b6(A8.aBJ,h,h,h,h,h,h,h,h,h,h,h,h,h),K.B9)
u=new E.e(a2.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=D.bxh(a2.gec(),!0,h,a8.v(0,"title"),h,h,h,h,h,h,h,u,h,1,h,new A.iGv(a2,a3),h,h,!1,h,h,I.bg,h)
t=new E.e(a2.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=D.n7h(a2.giP(),h,h,t,7,3,new A.iGx(a2,a3))
s=new E.e(a2.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=D.nsd($.dl(),a8.v(0,"due"),r,s,q,a3.gqF(),a7.f)
s=D.cx3(B.d(new E.e(a2.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
r=C.q.G(a7.r,5,480)
r=B.a([s,new B.a7(C.F,h,h,D.nsm(480,5,new A.iGy(a3,a7),new E.e(a2.a.c.a.c.b.b).j(g,f,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",e),5,r,112),h)],v)
p=a8.v(0,"estimate")
if(p!=null)r.push(new A.cx4(p,h))
s=B.h(r,C.k,h,C.b,C.j,8,C.c)
r=a2.a.c.a.c.b.b
o=D.cx3(B.d(new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
r=new E.e(r).j(d,a0,"\u512a\u5148\u5ea6",a1)
n=B.a([],y.T)
for(m=y.D,l=0;l<3;++l){k=M.j3[l]
j=new E.e(a2.a.c.a.c.b.b)
n.push(new D.Ea(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=B.h(B.a([o,D.n7d(!0,new A.iGz(a3,a7),n,a7.w,r,y.W)],v),C.k,h,C.b,C.j,8,C.c)
o=D.cx3(B.d(new E.e(a2.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),!0)
n=B.a([],v)
for(m=a7.x.a,l=0;l<3;++l){i=H.hP[l]
j=new E.e(a2.a.c.a.c.b.b)
n.push(new D.akM(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iGA(a3,i),h))}o=B.h(B.a([o,Ak.i3(n,I.av,8,8)],v),C.v,h,C.b,C.j,8,C.c)
n=a2.a.c.a.c.b.b
m=a7.y
j=a7.z
n=B.a([D.yk(m,!1,h,h,new A.iGB(a3,a7),!1,h,!1,h,h,B.d(new E.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),h,new B.a6(!0,new B.fK(!0,D.ns9(new A.iGC(a3,a7),h,m),h),h),h),D.yk(h,!1,h,h,new A.iGD(a3,a7),!1,h,!1,h,h,B.d(new E.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),j,new B.a6(!0,new B.fK(!0,D.nsv(new A.iGE(a3,a7),h,j),h),h),h)],v)
if(j){m=a2.a.c.a.c.b.b
n.push(new A.dlA(new E.e(m),new E.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a7.Q,new A.iGF(a3),h))}C.d.D(b0,B.a([new B.a7(C.F,h,h,w,h),u,t,new F.a5(new A.iGG(a2,a7,a8,a3),h),q,s,r,o,D.XB(n,h,h)],v))}return G.pL(!1,A.akS(B.h(b0,C.k,h,C.b,C.j,20,C.c),a9,!1,!0,b1),new A.iGI(a2),y.X)},
$S:z+14}
A.iGI.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iGu.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=Bf.ln[d]
x.W()
return null},
$S:2}
A.iGv.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGx.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGG.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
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
s=D.n77(x.a.c.a.c.gkX(),q.v(0,"project"),l,v,new A.iES(p,u),s,!0,u.d,o)
v=x.a.c.a.c.b.b
n=new E.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new E.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=B.a([],t)
for(r=0;r<5;++r)t.push(H.bT[r].a)
return G.bc(I.K,B.a([new B.u(k,l,s,l),new B.u(k,l,D.n77(x.a.c.a.c.gkU(),q.v(0,"assignee"),v,n,new A.iET(p,u),t,!0,u.e,o),l)],y.p),I.av,C.y,I.K,20,16,l)},
$S:z+5}
A.iES.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iET.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.iGy.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oy(C.i.a2(d))
x.W()}},
$S:92}
A.iGz.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d)
x.W()
return null},
$S:z+27}
A.iGA.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iGB.prototype={
$0(){var x=this.a,w=this.b
x.b=w.n_(!w.y)
x.W()
return null},
$S:0}
A.iGC.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:22}
A.iGD.prototype={
$0(){var x=this.a,w=this.b
x.b=w.ng(!w.z)
x.W()
return null},
$S:0}
A.iGE.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iGF.prototype={
$1(d){var x=this.a
x.b=x.b.oD(d)
x.W()
return null},
$S:2}
A.ihy.prototype={
$0(){return this.blc()},
blc(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:r={}
q=v.a
p=q.e
r.a=new N.ew(C.q.cs(p,60),C.q.a5(p,60),0)
p=new A.ihD(r,q)
u=v.b
t=y.aX
x=B.a2(u,C.ab,y.w).w.a.a<600?2:4
break
case 2:x=5
return B.ae(D.nmh(p,u,new A.ihc(r,q),q.d,t),$async$$0)
case 5:x=3
break
case 4:x=6
return B.ae(D.cr5(new A.ihd(r,q,p),u,t),$async$$0)
case 6:case 3:s=e
if(s!=null&&u.e!=null)q.f.$1(s.a*60+s.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.ihD.prototype={
$1(d){return new Ai.fg(new A.ihs(this.a,this.b),null)},
$S:7}
A.ihs.prototype={
$2(d,e){var x=this.a
return B.Q(D.nsx(1,new A.ihr(x,e),this.b.d,x.a),null,null)},
$S:521}
A.ihr.prototype={
$1(d){return this.b.$1(new A.ihq(this.a,d))},
$S:z+39}
A.ihq.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ihc.prototype={
$1(d){var x=null
return D.Km(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.igV(this.a,d))},
$S:z+8}
A.igV.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.ihd.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return D.bwP(B.a([new D.Bz(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.igT(d),!1,!1),new D.Bz(B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.igU(this.a,d),!0,!1)],y.i),u,v)},
$S:z+1}
A.igT.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.igU.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.keT.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aW(C.i.a2(d))},
$S:4}
A.lkS.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.lkR.prototype={
$1(d){return A.njg(new A.lkp(this.a))},
$S:103}
A.lkp.prototype={
$1(d){var x=this.a
return new B.bv(new A.lka(x),null,x.a.c,null)},
$S:136}
A.lka.prototype={
$2(d,e){return new F.a5(new A.ljW(this.a),null)},
$S:z+10}
A.ljW.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return T.vX(new A.ljq(w,x),new A.ljs(),new A.ljt(w),new A.lju(w,x),462,new A.ljv(w),v,null,y.N)},
$S:z+11}
A.ljv.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.lju.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oyF(x),this.b)},
$S:7}
A.ljs.prototype={
$1(d){return D.n7b(d,null,y.H)},
$S:z+12}
A.ljq.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new F.a5(new A.liG(e,x),null),this.b)},
$S:88}
A.liG.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bZL(this.b,x,new F.aw(x,y.O))}return x},
$S:9}
A.ljt.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=D.aZM(C.aC,v,B.d(new E.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===M.ep&&t.gjo().length!==0
x=B.b6(B8.v2,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new E.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.akS(A.oEP(B3.oY(D.akX(C.aC,x,B.d(new E.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),K.Es,w),!1,!1,!1,t)),v,!1,!1,s)},
$S:z+13}
A.le0.prototype={
$0(){return A.nOK(this.a)},
$S:0}
A.lfu.prototype={
$1(d){return d.lm()},
$S:z+0}
A.li5.prototype={
$1(d){var x=this.a.a.c
new A.lgz(d).$1(x.c)
x.W()
return null},
$S:1}
A.lgz.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.li6.prototype={
$1(d){var x,w=null,v=this.a,u=A.oyc(v),t=this.b,s=t.gj_(),r=v.a
if(s===0)t=new E.e(r.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{s=r.c.b.b
t=new E.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new E.e(s).dI(t.gj_())+")"}u=D.la(B.d(t,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),V.G0,!1,w,u)
t=v.a.c
s=t.e
r=B.b6(s?R.es:Ay.tw,w,w,w,w,w,w,w,w,w,w,w,w,w)
t=t.b.b
x=[u,D.la(B.d(s?new E.e(t).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new E.e(t).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),r,!1,w,new A.lgx(v))]
return Af.tq(C.d.gai(x),w,w,8,C.d.gb5(x),12)},
$S:z+7}
A.lgx.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.li7.prototype={
$1(d){var x=this.a.a.c
new A.lgw().$1(x.c)
x.W()
return null},
$S:3}
A.lgw.prototype={
$1(d){return d.a=M.fl},
$S:z+0}
A.li8.prototype={
$1(d){var x=this.a.a.c
new A.lgv(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lgv.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+0}
A.li9.prototype={
$1(d){var x=this.a.a.c
new A.lgu(this.b).$1(x.c)
x.W()
return null},
$S:3}
A.lgu.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lib.prototype={
$0(){return this.a},
$S:z+16}
A.lic.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=(e.b-1080)/2,r=u.a
if(s>r)r=s
x=B.aL(u.c,y.l)
w=u.d
v=w.length
if(v===0)x.push(u.e)
else x.push(D.aZF(B.d(new E.e(u.f.a.c.b.b).oi(v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t))
v=y.p
return Ba.t7(0,t,C.m,t,C.u,t,I.h5,t,t,t,!1,t,C.x,!1,B.a([new G.Ch(new B.K(r,24,r,32+u.b.r.d),new Bb.LW(B.a([new Bj.ob(B.h(x,C.k,t,C.b,C.j,16,C.c),t),Bk.Je(new A.lgt(w,u.f),w.length,t)],v),t),t)],v))},
$S:z+17}
A.lgt.prototype={
$2(d,e){var x=this.a,w=x[e]
return new A.boI(e===0,e===x.length-1,A.oxA(this.b,w),new F.aw("task-slab-row-"+w.a,y.O))},
$S:z+18}
A.l8u.prototype={
$1(d){return d.a===this.a.e},
$S:93}
A.l8v.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l8w.prototype={
$0(){var x=this.a,w=this.b
return A.bpD(x,w,new A.l83(x,w,this.c))},
$S:0}
A.l83.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.l8x.prototype={
$0(){return A.nOy(this.a,this.b)},
$S:0}
A.l7o.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.l7q.prototype={
$1(d){return d.y},
$S:z+2}
A.l7r.prototype={
$0(){var x=this.a,w=this.b
return A.bpD(x,w,new A.l7_(x,w,this.c))},
$S:0}
A.l7_.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l7s.prototype={
$0(){return A.eiL(this.a,this.b)},
$S:0}
A.l7t.prototype={
$0(){return A.nOy(this.a,this.b)},
$S:0}
A.l8T.prototype={
$3(d,e,f){var x=this.a.a.c.b.b,w=new E.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
return D.cxa(AF.nS,null,e,null,w+(x===H.ao?"\u060c ":" \xb7 ")+this.b)},
$S:z+20}
A.lff.prototype={
$0(){var x=this.a,w=x.a.c.oG(this.b),v=x.gfi(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
D.n_b(v,new E.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new E.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lf3(x,w))},
$S:0}
A.lf3.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.leH.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=F.a_(H.bh,0,y.P),w=J.O(x.a),x=x.b,v=new F.a0(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=null
r=s.b
t.a=r
s=L.Uv[C.q.a5(s.a,5)]
p.push(new D.FU(new B.N(E.aW(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.cxb(Aw.C7,s,q),q,q,new A.lev(t,d),!1,q,q,q,!1,q,q,q))}return D.XB(p,q,q)},
$S:z+21}
A.lev.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x.a)
return null},
$S:0}
A.leI.prototype={
$0(){return this.a.a.c.ov(this.b,this.c)},
$S:0}
A.ldH.prototype={
$0(){return A.l9A(this.a)},
$S:10}
A.lc8.prototype={
$1(d){return new Ai.fg(new A.lbL(this.a,this.b),null)},
$S:z+22}
A.lbL.prototype={
$2(d,e){return B.h(B.a([new F.a5(new A.lbh(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:121}
A.lbh.prototype={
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
r=B.a([],y.d)
for(q=y.F,p=0;p<3;++p){o=M.iV[p]
n=new E.e(x.a.c.b.b)
r.push(new D.rt(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=D.aZG(r,u,new A.laF(t,q),s,y.b3)
u=new E.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.a)
for(m=y.Y,p=0;p<3;++p){o=M.iZ[p]
l=new E.e(x.a.c.b.b)
n.push(new D.rt(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=D.aZG(n,u,new A.laH(t,q),r,y.B)
r=new E.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=D.n76(j,j,l.gkX(),r,new A.laI(t,q),m,j,t.c,k)
l=new E.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bT[p].a)
return G.bc(I.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,D.n76(j,j,x.a.c.gkU(),l,new A.laJ(t,q),n,j,t.d,k),j)],y.p),I.av,C.y,I.K,16,24,j)},
$S:z+5}
A.laF.prototype={
$1(d){return this.b.$1(new A.l9W(this.a,d))},
$S:z+23}
A.l9W.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.laH.prototype={
$1(d){return this.b.$1(new A.l9V(this.a,d))},
$S:z+24}
A.l9V.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.laI.prototype={
$1(d){return this.b.$1(new A.l9U(this.a,d))},
$S:17}
A.l9U.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.laJ.prototype={
$1(d){return this.b.$1(new A.l9T(this.a,d))},
$S:17}
A.l9T.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lc7.prototype={
$1(d){var x=this.b,w=x.a.c.b.b
return B.a([new B.Mo(new E.e(w).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),new A.lbM(x,d)),new B.Mo(new E.e(w).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),new A.lbN(this.a,x,d))],y.J)},
$S:480}
A.lbM.prototype={
$0(){A.nOK(this.a)
this.b.$0()},
$S:0}
A.lbN.prototype={
$0(){var x=this.b.a.c
new A.lbi(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbi.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m2Q.prototype={
$2(d,e){var x=null
return G.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+25}
A.maP.prototype={
$1(d){var x,w,v,u,t=null,s=this.a,r=s==null?t:s.$1(new A.mak(d,this.c))
if(r==null)r=A4.X6
s=B.a([this.b.$1(d)],y.p)
x=J.cv(r)
if(x.gf6(r)){w=x.gb5(r).b
s.push(D.Km(!1,B.d(x.gb5(r).a,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,t,w))}for(x=x.gC3(r),x=B.fm(x,1,t,x.$ti.l("cp.E")),w=x.$ti,x=new B.df(x,x.gaf(0),w.l("df<cp.E>")),w=w.l("cp.E");x.B();){v=x.d
if(v==null)v=w.a(v)
u=v.b
s.push(new D.Ap(new B.N(v.a,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,!1,!1,K.a2S,t))}return G.a3(B.h(s,C.k,t,C.b,C.f,24,C.c),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)},
$S:z+26}
A.mak.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maQ.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=p==null?q:p.$1(new A.mai(d,r.e))
if(o==null)o=A4.X6
p=B.d(r.b,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
x=G.a3(r.c.$1(d),C.m,q,C.u,q,q,q,q,q,q,!1,C.x)
w=B.a([],y.i)
for(v=J.iI(o),u=v.gC3(o),u=B.fm(u,1,q,u.$ti.l("cp.E")),t=u.$ti,u=new B.df(u,u.gaf(0),t.l("df<cp.E>")),t=t.l("cp.E");u.B();){s=u.d
if(s==null)s=t.a(s)
w.push(new D.Bz(new B.N(s.a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),s.b,!1,!1))}w.push(new D.Bz(B.d(r.d,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.maj(d),!1,!1))
if(v.gf6(o))w.push(new D.Bz(B.d(v.gb5(o).a,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),v.gb5(o).b,!0,!1))
return D.bwP(w,x,p)},
$S:z+1}
A.mai.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maj.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lwM.prototype={
$1(d){var x=this.a.a.c
x.w=Ae.eL[d]
x.W()
return null},
$S:2}
A.lwN.prototype={
$0(){return new F.a5(new A.lws(this.a,this.b,this.c),null)},
$S:z+6}
A.lws.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(G.C(B.a([G.R(i,1),new B.u(280,n,A.nPd(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nPd(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=D.c8(m)
x=(m==null?$.c7():m).b
m=h.c
m.toString
m=D.c8(m)
if(m==null)m=$.c7()
i=h.a.c
w=i.jb(i.Q)
i=h.a.c
v=i.b.e
u=B5.vc(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new E.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new E.e(i).gn4()
q=D.nsg(n,s,n,u.b,n,new E.e(i).ps(w,v),160*C.i.G(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new E.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.e.u(m.a.w),n,n,n,n,n),B.d(new E.e(h.a.c.b.b).aW(v),n,n,n,n,n,n,n,n,n,x.c,n,n,n,n,n),B.d(new E.e(h.a.c.b.b).oU(w,v),n,n,n,n,n,n,n,n,n,x.f,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(G.C(B.a([q,G.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oA9(h,h.a.c.Q))
i=A.lrM(h)
m.push(D.Km(!1,B.d(new E.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),Z.ek,n,i))
m=D.Xw(B.h(m,C.k,n,C.b,C.j,12,C.c),n,n,n)
h=A.ozg(h,l)
m=l?G.C(B.a([G.R(m,2),G.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.ovx(h)
if(m==null){m=B.a([new A1.hI(A.nNa(h),150,8,n),A.nMQ(h)],k)
if(o!=null)m.push(o)
m.push(A.nMw(h,220))}else{i=B.aL(A.nNa(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A1.hI(i,150,8,n),new A1.hI(B.a([A.nMQ(h),A.nMw(h,Math.max(220,m*7/12-57))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lqH.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lqI.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=D.c8(p)
if(p==null)p=$.c7()
x=q.c
x.toString
x=D.c8(x)
if(x==null)x=$.c7()
w=p.b.e.u(x.a.r)
x=this.b
p=B.bd(r,r,r,r,r,r,r,r,r,w,x)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=B7.ks(r,p,v,u==null?C.w:u)
q=q.a.c
s=new E.e(q.b.b).oY(q.Q,!0)
return B.d(t<=e.b?x:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,w,C.a1,r,r,r,r)},
$S:97}
A.lqJ.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lpY.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:116}
A.lpX.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.lx0.prototype={
$1(d){return new E.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:4}
A.lrV.prototype={
$0(){return A.lqY(this.a)},
$S:10}
A.lrz.prototype={
$1(d){return new A.aTK(this.a.a.c,this.b)},
$S:z+28}
A.lry.prototype={
$1(d){return B.a([new B.Mo(new E.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),new A.lri(this.b,d))],y.J)},
$S:481}
A.lri.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lsd.prototype={
$0(){return A.lvN(this.a)},
$S:10}
A.lwj.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.bwP(B.a([new D.Bz(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lvZ(d),!1,!1),new D.Bz(B.d(new E.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lw_(d),!0,!0)],y.i),x,v)},
$S:z+1}
A.lvZ.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lw_.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lvy.prototype={
$1(d){return new B.n(AD.Ks,d,null)},
$S:25}
A.ltC.prototype={
$1(d){var x=this.a
new A.ltd(x,d).$0()
x.W()
return null},
$S:z+44}
A.ltd.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ltD.prototype={
$1(d){var x=this.a
new A.ltc(x,d).$0()
x.W()
return null},
$S:8}
A.ltc.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.ltE.prototype={
$1(d){var x=this.a
new A.lta(x,d).$0()
x.W()
return null},
$S:z+30}
A.lta.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.ltF.prototype={
$1(d){var x=this.a
new A.lt9(x,d).$0()
x.W()
return null},
$S:3}
A.lt9.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.ltG.prototype={
$2(d,e){return new E.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:z+31}
A.ltH.prototype={
$1(d){var x=this.a
new A.lt8(x,d).$0()
x.W()
return null},
$S:8}
A.lt8.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.ltI.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=y.p,r=x.d
return e.b>=760?G.C(B.a([G.R(B.h(B.a([v,u,t],s),C.k,w,C.b,C.j,24,C.c),2),G.R(r,3)],s),C.v,w,C.b,C.j,24,w,w):B.h(B.a([v,r,u,t],s),C.k,w,C.b,C.j,24,C.c)},
$S:49}
A.iMj.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new E.e(p),n=q.gc_(),m=n.f?n.jl(o):C.dE,l=o.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),k=n.r?r:E.qK(n.a,n.b),j=B.U(2020,1,1,0,0,0,0),i=B.U(2040,12,31,0,0,0,0)
k=D.nse($.dl(),m.v(0,"start"),j,r,l,i,n.gpB(),k)
i=o.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
l=n.c
j=C.q.cs(l,60)
l=C.q.a5(l,60)
x=m.v(0,"end")
w=o.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=n.d
v=B.a([],y.Z)
for(u=y.R,t=0;t<3;++t){s=H.bh[t]
v.push(new D.rt(s.a,new B.N(E.aW(s.b,p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),u))}p=D.aZG(v,w,new A.iLY(q),n,y.N)
n=o.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
w=o.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([k,new A.cxG(new N.ew(j,l,0),new A.iLZ(q),i,x,r),p,D.n7h(r,m.v(0,"note"),w,n,5,2,new A.iM_(q))],y.p),C.k,r,C.b,C.f,16,C.c)},
$S:87}
A.iLZ.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gc_()
new A.iLs(x,d).$0()
w.W()}},
$S:z+32}
A.iLs.prototype={
$0(){var x=this.b
return this.a.gc_().c=x.a*60+x.b},
$S:0}
A.iLY.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLt(x,d).$0()
w.W()
return null},
$S:1}
A.iLt.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iM_.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLr(x,d).$0()
w.W()
return null},
$S:1}
A.iLr.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lN_.prototype={
$0(){return new F.a5(new A.lM0(this.a),null)},
$S:z+6}
A.lM0.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3=null,b4=B.S(b5,C.z)
b4=b4==null?b3:b4.gR()
x=(b4==null?C.w:b4).Z(1)
w=b6.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c\xa0":"\xa0\xb7\xa0"
b4=this.a
t=b4.a.c.gnN()
s=new E.e(b4.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.p
q=B.a([],r)
if(t.length===0)q.push(D.yk(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=t.length,o=0;n=t.length,o<n;t.length===p||(0,B.H)(t),++o)q.push(A.oBt(b4,t[o]))
p=b4.a.c.b.b
m=B.d(new E.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3)
p=n===0?b3:new E.e(p).nY(new B.aU(t,new A.lLm(),B.aM(t).l("aU<1>")).gaf(0),t.length)
p=p==null?b3:B.d(p,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3)
q.push(D.yk(b3,!1,b3,B_.TG,new A.lLn(b4),!1,b3,b3,b3,p,m,b3,b3,b3))
l=new A.VJ(s,q,AZ.ik)
k=b4.a.c.gnZ()
q=new E.e(b4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
s=B.a([],r)
if(k.length===0)s.push(D.yk(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=F.a_(k,0,y._),n=J.O(p.a),p=p.b,m=new F.a0(n,p),j=y.w,i=y.ch,h=y.O;m.B();){g=m.c
g=g>=0?new B.v(p+g,n.gF()):B.M(B.Z())
f=g.a
e=g.b
g=b4.c.q(i)
g=g==null?b3:g.w.c
if(g==null)g=$.c7()
d=b4.c.q(i)
d=d==null?b3:d.w.c
if(d==null)d=$.c7()
d=d.a.dx.v(0,L.Uv[C.q.a5(f,5)])
d.toString
d=D.eL(g.a,d,7)
g=b4.a.c.b.b
a0=e.a
a1=E.aW(a0[3],g)
g=new E.e(g).nM(e)
a2=b4.c
a2.toString
a2=B.a2(a2,C.z,j)
a2=a2==null?b3:a2.w
a2=a2==null?b3:a2.gR()
if((a2==null?C.w:a2).Z(1)>=1.5)a2="\n"
else a2=b4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
s.push(new D.FU(new B.N(a1,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(g+a2+b4.a.c.c4(a0[4]),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.u(14,14,new D.fE(d,b3,C.C,b3),new F.aw("today-blocks-lead-"+f,h)),b3,b3,b3,!1,b3,b3,b3,!1,b3,b3,b3))}s.push(D.yk(b3,!1,b3,Aq.rb,new A.lLo(b4),!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
a3=new A.VJ(q,s,A3.nx)
a4=b4.a.c.gmJ()
s=new E.e(b4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(a4.length===0)q.push(D.yk(b3,!1,b3,b3,b3,!1,b3,b3,b3,b3,B.d(new E.e(b4.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),b3,b3,b3))
for(p=a4.length,o=0;o<a4.length;a4.length===p||(0,B.H)(a4),++o){a5=a4[o]
n=b4.a.c.b.b
m=E.aW(a5.b,n)
n=new E.e(n).gcr()[B.b5(a5.f)-1]
i=b4.c
i.toString
i=B.a2(i,C.z,j)
i=i==null?b3:i.w
i=i==null?b3:i.gR()
if((i==null?C.w:i).Z(1)>=1.5)i="\n"
else i=b4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
q.push(new D.FU(new B.N(m,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(n+i+b4.a.c.c4(a5.d),b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.c4(B1.qa,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,new F.aw("today-later-lead-"+a5.a,h)),b3,b3,new A.lLp(b4,a5),!1,b3,b3,b3,!1,b3,b3,b3))}a6=new A.VJ(s,q,A3.nz)
s=new E.e(b4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
q=B.a([],r)
for(p=F.a_(H.bT,0,y.P),n=J.O(p.a),p=p.b,m=new F.a0(n,p);m.B();){j=m.c
j=j>=0?new B.v(p+j,n.gF()):B.M(B.Z())
a7=j.b
i=a7.a
g=b4.a.c
d=g.b.b
a0=a7.b
a1=E.aW(a0,d)
j=L.Uv[C.q.a5(j.a,5)]
d=E.aW(a0,d)
a8=g.jk(i)
A:{if(a8!=null){g=b4.a.c.b.b
g=E.aW(a8.b,g)
break A}g=new E.e(b4.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}q.push(new D.FU(new B.N(d,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.N(g,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3),new B.a6(!0,new D.Kl(a1,b3,36,j,b3,new F.aw("today-team-lead-"+i,h)),b3),b3,b3,b3,!1,b3,b3,b3,!1,b3,b3,b3))}a9=new A.VJ(s,q,A3.m8)
s=b4.a.c.jw(H.iQ)
b0=P.lm(new A.lLr(b4,u),b4.a.c.a.e.$0(),s,y.k)
s=new A.lMk()
b1=new F.co(A.oBR(b4),b4.w)
b2=new F.co(A.oCm(b4),b4.y)
q=b4.a.c.b.b
p=$.dl()
n=new E.e(q).gcr()[B.b5(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new E.e(q).hH(p)
q=b4.c
q.toString
q=D.c8(q)
if(q==null)q=$.c7()
j=b4.c
j.toString
j=D.c8(j)
if(j==null)j=$.c7()
j=B.d(n+m+p,b3,b3,b3,b3,b3,b3,b3,b3,b3,q.b.e.u(j.a.Q),b3,b3,b3,b3,b3)
q=new E.e(b4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
p=b4.c
p.toString
p=D.c8(p)
if(p==null)p=$.c7()
n=b4.c
n.toString
n=D.c8(n)
if(n==null)n=$.c7()
n=B.a([B.h(B.a([j,B.J(b3,b3,b3,B.d(q,b3,b3,b3,b3,b3,b3,b3,b3,b3,p.b.b.u(n.a.r),b3,b3,b3,b3,b3),!1,b3,b3,b3,b3,b3,!1,b3,!1,b3,b3,!0,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,b3,C.o,b3)],r),C.v,b3,C.b,C.j,4,C.c)],r)
if(v)C.d.D(n,B.a([U.lT(b3,B.a([new U.fu(b3,b3,B.a([b1,C.an,b2],r))],y.S),A2.nX,Q.dC,Q.fD),A.oBf(b4,l,a9,t.length!==0),G.C(B.a([G.R(s.$1(B.a([a3,a6],r)),1),G.R(b0,1)],r),C.v,b3,C.b,C.j,24,b3,b3)],r))
else C.d.D(n,B.a([b1,b2,B.iy(l,b4.x,b3,b3),a3,a9,b0,a6],r))
return s.$1(n)},
$S:9}
A.lLm.prototype={
$1(d){return d.y},
$S:z+2}
A.lLn.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lLo.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lLp.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLr.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j=this.a,i=new E.e(j.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),h=B.a([],y.p)
if(J.fh(j.a.c.z.a[0]))h.push(D.yk(k,!1,k,k,k,!1,k,k,k,k,B.d(new E.e(j.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,k,k))
for(x=F.a_(j.a.c.z.a[0],0,y.n),w=J.O(x.a),x=x.b,v=new F.a0(w,x),u=y.O,t=this.b,s=e.b;v.B();){r=v.c
r=r>=0?new B.v(x+r,w.gF()):B.M(B.Z())
q=r.b
p=q.a
switch(p[1].a){case 0:o=R.cW
break
case 1:o=AV.lG
break
case 2:o=Ar.zc
break
case 3:o=Bc.kC
break
default:o=k}n=j.a.c
n=new E.e(n.b.b).l3(q,n.cW(p[3]))
m=j.a.c.b.b
l=E.aW(p[4],m)
p=p[0]
s.toString
p=new E.e(m).oR(p,s)
h.push(new D.FU(new B.N(n,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N(l+t+B.jF(p," ","\xa0"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.c4(o,k,k,k,k,k,k,k,k,k,k,k,k,new F.aw("today-feed-lead-"+r.a,u)),k,k,k,!1,k,k,k,!1,k,k,k))}return new A.VJ(i,h,Bi.pL)},
$S:z+33}
A.lMk.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lE3.prototype={
$3$level(d,e,f){var x=f?Q.fD:Q.m5
return U.lT(null,B.a([new U.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nX,Q.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:174}
A.lG7.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.lGv.prototype={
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
return B.ae(D.cr5(new A.lH6(p,r,48*u,q,v.d,v.e,v.f),t,y.N),$async$$0)
case 2:s=e
if(r.c!=null&&s!=null){r=r.a.c
q=r.a
q.o_(s)
r.z=q.giU()
r.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lH6.prototype={
$1(d){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=B.d(p,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),n=r.b,m=B.a([new D.Bz(B.d(new E.e(n.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),new A.lGG(d),!1,!1)],y.i),l=r.c,k=r.d>1.4?3:5,j=B.a([],y.b8)
for(x=r.e,w=x.length,v=y.s,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=n.a.c
j.push(new Ab.bV(E.aW(t.b,s.b.b),q,q,q,q,B.a([s.c4(t.d)],v),q,!0,t.a))}x=r.r
return D.bwP(m,Ab.qA(!0,j,q,new A.lGH(n,r.f,x),new A.lGI(n),q,q,new A.lGJ(l,n),new A.lGK(x,n),l*k,q,new A.lGM(d),q,p),o)},
$S:z+1}
A.lGG.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lGM.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aQ(x)
return null},
$S:z+34}
A.lGI.prototype={
$2(d,e){var x=null,w="Search tasks",v="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",u="Aufgaben durchsuchen",t=this.a.a.c.b.b
return D.bxh(e.a,!0,x,x,e.b,x,x,x,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,x,x,x,1,x,x,new A.lGx(e),Am.k3,!1,new E.e(t).j(w,v,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",u),x,I.bg,x)},
$S:z+35}
A.lGx.prototype={
$1(d){return this.a.c.$0()},
$S:1}
A.lGH.prototype={
$1(d){var x=null
return new B.n(AO.aX,B.d(new E.e(this.a.a.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),x,x,x,x,x,x,x,x,x,this.b.f.u(this.c.w),x,x,x,x,x),x)},
$S:27}
A.lGJ.prototype={
$3(d,e,f){return new B.t(new B.D(0,1/0,this.a,1/0),new A.dkv(e.a,f.k(0,C.t),f.k(0,C.B),this.b.a.c.b.b===H.ao,null),null)},
$S:z+36}
A.lGK.prototype={
$3(d,e,f){var x=null,w=this.b.c
w.toString
w=D.c8(w)
if(w==null)w=$.c7()
return B.h(B.a([e,new G.au(1,C.R,new D.fE(D.kx(this.a,x,w.d.a.d),new B.n(B0.b1,f,x),C.C,x),x)],y.p),C.k,x,C.b,C.f,8,C.c)},
$S:125}
A.lFw.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new E.e(t).oa(s)
u=new E.e(u.a.c.b.b).oJ(x)
t=w.e
t=w.d?t.Q:t.w
return new B.hf(B.J(v,v,v,Ac.cJ(C.F,B.d(x,M.jh,v,v,v,v,v,v,v,v,w.c.a.v6(t,Y.a5,44,1.1),v,C.U,v,v,v),Ad.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lG8.prototype={
$3(d,e,f){var x=this,w=null,v=x.b.a
if(x.a){v=v.c.b.b
v=E.aW(x.c.b,v)}else v=new E.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
return B.d(v,M.jg,w,w,w,w,w,w,w,w,x.d.c.u(e),w,w,w,w,w)},
$S:362}
A.lG9.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lGa.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=D.Km(!1,B.d(new E.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Av.G1,Ah.hG,s.gop())
s=u.b.length===0
x=s?t:u.c
w=D.la(B.d(new E.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.FY,!1,Ah.i_,x)
if(u.d)v=Af.tq(q,t,t,8,w,12)
else{s=s?t:u.c
v=D.Km(!1,B.d(new E.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.FX,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new G.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,16,C.c)},
$S:16}
A.lJ2.prototype={
$4(d,e,f,g){var x,w,v=null,u=this.a,t=u.dx,s=t.v(0,g)
s.toString
x=this.b.c
x.toString
x=D.c8(x)
s=D.eL(u,s,(x==null?$.c7():x).d.a.e)
x=this.c
w=t.v(0,g)
w.toString
w=B.d(e,v,v,v,v,v,v,v,v,v,x.r.u(u.jd(w)),v,v,v,v,v)
t=t.v(0,g)
t.toString
return new D.fE(s,new B.n(Ag.f3,B.J(v,v,v,B.h(B.a([w,Ac.cJ(C.F,B.d(f,v,v,v,v,v,v,v,v,v,x.c.cC(u.jd(t),Y.a5),v,v,v,v,v),Ad.aB)],y.p),C.k,v,C.cU,C.j,4,C.c),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,e+", "+f,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v),C.C,new F.aw("today-stat-"+d,y.O))},
$S:z+37}
A.lIP.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=B.S(d,C.z)
p=p==null?q:p.gR()
p=(p==null?C.w:p).Z(1)
x=r.a
w=x.a.c
v=new E.e(w.b.b).dI(w.gj6().length)
u=new E.e(x.a.c.b.b).aW(r.b)
w=x.a.c.b.b
t=new A.dlj(new E.e(w),r.c,e.b/p<260,q)
p=r.d
s=y.p
s=B.a([U.lT(q,B.a([new U.fu(q,q,B.a([p.$4("tasks",new E.e(w).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),v,K.wo),C.an,p.$4("hours",new E.e(x.a.c.b.b).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),u,K.yx)],s))],y.S),L.e3K,Q.dC,Q.fD)],s)
if(e.d<1/0)s.push(G.R(t,1))
else{p=B.S(d,C.z)
p=p==null?q:p.gR()
s.push(new B.u(q,132*C.i.G((p==null?C.w:p).Z(1),1,1.5),t,q))}return B.h(s,C.k,q,C.b,C.j,16,C.c)},
$S:16}
A.lEq.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.ig1.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iwE.prototype={
$2(d,e){var x,w=null,v=this.b,u=D.kx(v,w,8),t=this.a,s=t.c
if(s<=0)v=Bh.en
else{x=e.d
x=C.i.G(x*s,16,x)
v=D.eL(v,this.c,8)
v=new B.u(16,x,new D.fE(v.Iv(t.d?w:0),w,C.C,w),w)}return new D.fE(u,new B.a7(AE.be,w,w,v,w),C.C,w)},
$S:z+38}
A.lZM.prototype={
$1(d){return new D.a2L(d,null)},
$S:z+40}
A.lZu.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new E.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new E.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return D.bwP(B.a([new D.Bz(B.d(new E.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZ7(d),!1,!1),new D.Bz(B.d(new E.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZ8(d),!1,!0),new D.Bz(B.d(new E.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZ9(d),!0,!1)],y.i),u,v)},
$S:z+1}
A.lZ7.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZ8.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZ9.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_s.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lY5.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="maya",g="Fieldwork Studio",f=this.a,e=f.a.c
if(!e.f){x=B.b6(A8.aBc,i,i,i,i,i,i,i,i,i,i,i,i,i)
e=e.b.b
w=B.d(new E.e(e).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
return A.akS(D.Xw(D.akX(B.a([D.Km(!1,B.d(new E.e(e).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,i,new A.lXL(f))],y.p),x,i,K.bru,w),i,i,i),i,!1,!0,i)}v=B.a2(d,C.ab,y.w).w.a.a>=1024
e=B.a([],y.z)
for(x=F.a_(B.a([new B.v(f.w,O.aG),new B.v(f.x,O.bp),new B.v(f.y,O.bp),new B.v(f.z,O.aG)],y.aP),0,y.b),w=J.O(x.a),x=x.b,u=new F.a0(w,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,w.gF()):B.M(B.Z())
s=t.a
r=t.b
t=f.a.c.b.b
e.push(new D.a2M(r.a,new E.e(t).gkh()[s].a,new E.e(t).gkh()[s].b,r.b))}x=f.a.c
w=x.CW
u=B.a([],y.m)
for(q=0;q<4;++q){t=H.bJ[q].a
p=A5.rq[t]
o=new E.e(f.a.c.b.b)
u.push(new D.XA(new B.c4(p,i,i,i,i,i,i,i,i,i,i,i,i,i),new B.N([o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),o.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)))}t=f.a.c
p=t.r
o=t.as
if(v)n=new F.a5(new A.lXM(f),i)
else{n=new E.e(t.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
n=new D.XD(A.lrM(f),Z.ek,n,i,i,K.b5f,i)}t=t.cW(h)
m=B.d(f.a.c.cW(h),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
l=f.a.c
k=l.b.b
j=B.d(new E.e(k).j(g,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",g),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
m=D.XB(B.a([D.yk(i,!1,i,new D.Kl(t,i,36,i,i,i),new A.lXN(f),!1,new E.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")+", "+l.cW(h),!1,i,j,m,i,i,i)],y.p),i,i)
switch(f.a.c.r.a){case 0:t=A.oCG(f)
break
case 1:t=A.oyT(f)
break
case 2:t=A.ozS(f)
break
case 3:t=A.ozE(f)
break
default:t=i}return D.nsy(new D.bx3(t,u,p.a,new A.lXO(f),i,!1,new A.edf(v,i),n,m,o==null,i),x.gpE(),w,e)},
$S:138}
A.lXL.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(H.bj)
return null},
$S:0}
A.lXO.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lXM.prototype={
$2(d,e){var x,w,v,u=null,t="Add entry",s="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",r="Eintrag hinzuf\xfcgen",q=D.c8(d)
if(q==null)q=$.c7()
x=q.c.V(C.ot).gdc()
w=this.a
x=At.Ak(d,new E.e(w.a.c.b.b).j(t,s,"\u8a18\u9332\u3092\u8ffd\u52a0",r),q.b.e.zH(D.pX(C.ag),C.ag))+20+8<=e.b-x?Z.ek:u
v=A.lrM(w)
return D.Km(!1,B.d(new E.e(w.a.c.b.b).j(t,s,"\u8a18\u9332\u3092\u8ffd\u52a0",r),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x,u,v)},
$S:z+41}
A.lXN.prototype={
$0(){return this.a.bv(H.o4)},
$S:0}
A.kMO.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kMP(w),t=new A.kMQ(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return D.ns6(q,new A.kML(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kMM(u),new A.kMN(u),M.i8,s,"Stint")},
$S:z+42}
A.kMP.prototype={
$1(d){var x=this.a
return new A.clk(x.gfw(),x.e)},
$S:7}
A.kMQ.prototype={
$1(d){var x=this.a,w=D.o3K(x.r,x.f,d)
if(x.c)return w.lD(Bm.hY)
return w},
$S:z+43}
A.kMM.prototype={
$1(d){return B.a([A.njg(this.a)],y.ci)},
$S:150}
A.kMN.prototype={
$1(d){return A.njg(this.a)},
$S:103}
A.kML.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oE(!0,q)
r=this.a
x=B.az(y.c7,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kMJ(r))}return new P.ho(s,B.hy(Bl.Dn(new AT.hw(x,e,t),new A.kMK(r)),q),t)},
$S:z+29}
A.kMK.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kMJ.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mbs.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:128};(function installTearOffs(){var x=a._instance_0u
x(A.c_2.prototype,"giv","cd",4)
var w
x(w=A.bra.prototype,"gi9","hl",3)
x(w,"gip","eb",4)
x(w,"gkT","i5",3)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.cxb,A.cxG,A.cx4,A.dlA,A.boI,A.VJ,A.dlj,A.dr1,A.dkv,A.edf])
x(B.d6,[A.eSu,A.eSr,A.iEj,A.iEk,A.iGu,A.iGv,A.iGx,A.iES,A.iET,A.iGy,A.iGz,A.iGA,A.iGC,A.iGE,A.iGF,A.ihD,A.ihr,A.ihc,A.ihd,A.keT,A.lkS,A.lkR,A.lkp,A.ljv,A.lju,A.ljs,A.ljt,A.lfu,A.li5,A.lgz,A.li6,A.li7,A.lgw,A.li8,A.lgv,A.li9,A.lgu,A.l8u,A.l7o,A.l7q,A.l8T,A.leH,A.lc8,A.laF,A.laH,A.laI,A.laJ,A.lc7,A.lbi,A.maP,A.mak,A.maQ,A.mai,A.lwM,A.lpY,A.lpX,A.lx0,A.lrz,A.lry,A.lwj,A.lvy,A.ltC,A.ltD,A.ltE,A.ltF,A.ltH,A.iLZ,A.iLY,A.iM_,A.lLm,A.lMk,A.lE3,A.lG7,A.lH6,A.lGM,A.lGx,A.lGH,A.lGJ,A.lGK,A.lFw,A.lG8,A.lJ2,A.lZM,A.lZu,A.lXO,A.kMP,A.kMQ,A.kMM,A.kMN,A.mbs])
x(B.dV,[A.eSs,A.eSt,A.ePU,A.iDL,A.iDM,A.iJk,A.iIY,A.iGI,A.iGG,A.ihs,A.lka,A.ljW,A.ljq,A.liG,A.lic,A.lgt,A.lbL,A.lbh,A.m2Q,A.lws,A.lqI,A.ltG,A.ltI,A.iMj,A.lM0,A.lLr,A.lGI,A.lG9,A.lGa,A.lIP,A.ig1,A.iwE,A.lY5,A.lXM,A.kMO,A.kML])
x(B.k,[A.bZL,A.aTK,A.bQu,A.clk])
x(B.m,[A.c_2,A.c_v,A.bra,A.ed3])
x(B.dR,[A.iGB,A.iGD,A.ihy,A.ihq,A.igV,A.igT,A.igU,A.le0,A.lgx,A.lib,A.l8v,A.l8w,A.l83,A.l8x,A.l7r,A.l7_,A.l7s,A.l7t,A.lff,A.lf3,A.lev,A.leI,A.ldH,A.l9W,A.l9V,A.l9U,A.l9T,A.lbM,A.lbN,A.maj,A.lwN,A.lqH,A.lqJ,A.lrV,A.lri,A.lsd,A.lvZ,A.lw_,A.ltd,A.ltc,A.lta,A.lt9,A.lt8,A.iLs,A.iLt,A.iLr,A.lN_,A.lLn,A.lLo,A.lLp,A.lGv,A.lGG,A.lEq,A.lZ7,A.lZ8,A.lZ9,A.m_s,A.lXL,A.lXN,A.kMK,A.kMJ])
w(A.d9H,B.nL)})()
B.cy(b.typeUniverse,JSON.parse('{"cxb":{"i":[],"b":[]},"cxG":{"i":[],"b":[]},"cx4":{"i":[],"b":[]},"bZL":{"k":[],"b":[]},"boI":{"i":[],"b":[]},"aTK":{"k":[],"b":[]},"c_v":{"m":["aTK"]},"VJ":{"i":[],"b":[]},"bra":{"m":["clk"]},"bQu":{"k":[],"b":[]},"clk":{"k":[],"b":[]},"c_2":{"m":["bZL"]},"dlA":{"i":[],"b":[]},"d9H":{"X":[]},"dlj":{"i":[],"b":[]},"dr1":{"i":[],"b":[]},"dkv":{"i":[],"b":[]},"edf":{"i":[],"b":[]},"ed3":{"m":["bQu"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),D:x("Ea<en>"),x:x("Ea<A>"),j:x("rt<eS>"),E:x("rt<ef>"),R:x("rt<l>"),Y:x("rt<ek>"),F:x("rt<el>"),A:x("rt<r>"),k:x("aX"),I:x("e2"),U:x("o<Kn>"),u:x("o<Ng>"),m:x("o<XA>"),i:x("o<Bz>"),V:x("o<Aq>"),T:x("o<Ea<en>>"),f:x("o<Ea<A>>"),G:x("o<rt<eS>>"),Q:x("o<rt<ef>>"),Z:x("o<rt<l>>"),a:x("o<rt<ek>>"),d:x("o<rt<el>>"),K:x("o<rt<r>>"),g:x("o<Ri>"),o:x("o<Nj>"),z:x("o<a2M>"),bT:x("o<f>"),am:x("o<fM>"),e:x("o<cF>"),c:x("o<dd>"),b8:x("o<bV>"),aP:x("o<+(dM<m<k>>,jv)>"),J:x("o<+label,run(l,~())>"),ci:x("o<d4<@>>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),L:x("o<be?>"),r:x("al<fk>"),cl:x("al<m<k>>"),c1:x("al<c_v>"),t:x("al<bra>"),w:x("eT"),W:x("en"),aX:x("ew"),b:x("+(dM<m<k>>,jv)"),P:x("+id,name(l,+(l,l,l,l))"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),c7:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),b3:x("el"),v:x("lE<l>"),O:x("aw<l>"),cb:x("aw<l?>"),l:x("b"),C:x("V"),cE:x("aH<f?>"),aY:x("aH<aD?>"),ch:x("aU8"),y:x("A"),bk:x("r"),q:x("x"),d1:x("f?"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
L.bqR=new D.Rd(64,20,null)
L.Uv=x([K.Bb,K.wo,K.yx,K.Bc,K.wp],B.L("o<wu>"))
L.cwd=new AX.wD(12)
L.e3K=new B.cj([1,L.cwd],B.L("cj<x,pi>"))
L.brk=new D.akV(null,24,null)
L.ejO=new B.n(A6.Kt,L.brk,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pdz","o99",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.np8(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(P.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["PRe8tDyrgJLOZiiPmTzg0SHYPWQ="]=a.current})($__dart_deferred_initializers__);