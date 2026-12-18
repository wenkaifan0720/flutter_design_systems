((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Z,Ae,Af,Ag,Ah,A4,U,G,Ai,Aj,V,Ak,Al,Am,An,Ao,Ap,Aq,Ar,As,W,At,A={
nS6(d,e,f,g,h,i,j){return new A.bqK(g,j,i,f,d,e,h,null)},
cDO:function cDO(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
f0U:function f0U(d,e){this.a=d
this.b=e},
f0T:function f0T(d){this.a=d},
cCY:function cCY(d,e,f,g){var _=this
_.d=d
_.w=e
_.x=f
_.a=g},
eZt:function eZt(d,e){this.a=d
this.b=e},
eZs:function eZs(d){this.a=d},
bqK:function bqK(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.a=k},
nPn(d){var x,w,v,u,t,s=null,r=Q.wf(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aY(q)
w=new D.e(d.a.c.b.b).mK(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aY(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=L.dS
break A}t=L.eS
break A}r=A.na6(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aY(o)
u=new D.e(d.a.c.b.b).mK(o)
return B.a([r,A.na6(s,s,new D.e(d.a.c.b.b).q0(n),w,s,x,u)],y.V)},
oxT(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pk(x.gpB(),t)
x=A.na6(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nP2(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wd(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
s=Q.we(s)
return B.h(B.a([E.a3v(x,B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.b0J(new E.bzV(t.c,t.a,t.b,p,0,60,r,s,x),!1,x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nOJ(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.ds(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dq():m).b.y,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.ds(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.dq():m).b.y,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wb(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bA2(n,m,new A.kgz(d),new D.e(x.b.b).glb(),Q.wc(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.a3v(w,B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.b0J(p,!1,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
oBe(d){var x=null
return AU.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.lmy(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lmA(d),y.H)},
oAQ(d){return new A.lfN(d)},
nQX(d){var x
d.e.fJ(M.dr)
x=d.a.c
new A.lhf().$1(x.c)
x.W()},
oBa(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.c,j=l.gjo(),i=J.hf(d.a.c.z.a[3])&&k.gng()
l=d.a.c
x=l.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b0G(B.a([E.Yj(E.ta(B.b6(AR.qc,m,m,m,m,m,m,m,m,m,m,m,m,m),m,l.gdV(),!1,x,m),x),d.giB()],v),m,m,w)
t=new A.liA()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(m,m,m,E.nwi(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),m,new A.ljH(d)),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
w=A.oAz(d)
l=k.giZ()
s=d.a
if(l===0)l=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{l=s.c.b.b
l=new D.e(l).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(l).dL(k.giZ())+")"}w=E.k5(B.d(l,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),V.G3,!1,m,w,m)
l=d.a.c
s=l.e
r=B.b6(s?U.es:Al.tz,m,m,m,m,m,m,m,m,m,m,m,m,m)
l=l.b.b
l=B.a([x,A7.tr(w,m,m,8,E.k5(B.d(s?new D.e(l).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(l).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),r,!1,m,new A.ljI(d),m),8)],v)
if(k.giZ()>0){x=B.a([],v)
w=k.a
if(w!==K.fn)x.push(t.$2(new D.e(d.a.c.b.b).tq(w),new A.ljJ(d)))
for(w=k.d,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c7(s),new A.ljK(d,s)))}for(w=k.e,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cZ(s),new A.ljL(d,s)))}l.push(Aa.hX(x,M.av,C.w,8,8))}if(d.a.c.e)l.push(A.ozJ(d))
x=d.a
if(i){w=B.b6(Am.zi,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
p=B.d(new D.e(r).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
o=A.oAQ(d)
n=E.bzT(E.k5(B.d(new D.e(r).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),m,!1,m,o,m),w,p,q)
w=s}else{w=B.b6(V.FX,m,m,m,m,m,m,m,m,m,m,m,m,m)
s=x.c
r=s.b.b
q=B.d(new D.e(r).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
n=E.bzT(m,w,B.d(new D.e(r).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),q)
w=s}x.toString
if(w.y!==K.eq){l=B.aL(l,y.l)
l.push(d.jR(new A.ljN(n)))
return E.na4(A.aos(B.h(l,C.k,m,C.b,C.j,16,C.c),m,1040,!0,u),w.gdV())}l=B.aL(l,y.l)
x=j.length
if(x===0)l.push(n)
else l.push(E.a3v(m,B.d(new D.e(d.a.c.b.b).oo(x),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)))
return E.na4(A.aos(B1.t9(0,m,C.m,m,C.u,m,M.h6,m,m,m,!1,m,C.y,!1,B.a([new B9.ob(B.h(l,C.k,m,C.b,C.j,16,C.c),m),Ba.Jl(new A.ljO(j,d),j.length,m),Bb.a0r],v)),m,1040,!1,u),w.gdV())},
ozJ(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nQr(d,W.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.f0Y(B.d(new D.e(m.b.b).or(W.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),R.awD),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bd(M.L,B.a([m,E.RF(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,x.goq())],w),M.ax,C.w,M.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new W.lD(q,u).gag(0)===0?p:s.c
v.push(new E.CX(R.a1x,r,s.a,s.d,s.f,p,!1,p))}return B.h(B.a([x,E.na_(v,!1,m)],w),C.k,p,C.b,C.j,8,C.c)},
ozX(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cu([p],o),m=d.a.c
if(m.e)x=W.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hu(new E.Yf(x,C.n,q,q),q):new A.aTm(o.cZ(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c7(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hK(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=f&&d.a.c.e
t=E.uU(new B.a6(!0,o,q),new A.lac(d,e),x,m,v,w,q)
o=d.a.c
if(o.e)t=new B.cV(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.nwm(t,B.a([new Ac.ej(m,q,new A.lad(d,n,e),!1,q),new Ac.ej(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.lae(d,n),!0,q)],y.C))
if(d.a.c.e)return s
r=F.D(B.a([F.R(s,1),new B.n(AQ.mj,A.oA6(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q)
if(!f)return r
p=d.c
p.toString
p=E.ds(p)
return new B.ad(new B.ai(q,q,new B.c7(C.p,C.p,new B.au((p==null?$.dq():p).a.f,1,C.O,-1),C.p),q,q,q,q,C.V),C.cL,r,q)},
nQr(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.n8(d.a.c.z.a[3],new A.l95(e)).cK(0,new A.l96()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}x=B.d(x,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
u=B.b6(s?Ak.L5:U.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.a3t(x,new A.l97(d,e,s),u,!1),new E.a3t(B.d(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l98(d,e),B.b6(B3.v5,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.a3t(B.d(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.l99(d,e),B.b6(AP.nk,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.o)},
oA6(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===H.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.nwc(new A.laC(t+s+f),A.nQr(d,e),u)},
bq5(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq5=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$bq5)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq5,w)},
nQL(d,e){return A.bq5(d,e,new A.lh0(d,e))},
ejI(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejI=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbO(null,new A.lgr(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejI)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq5(d,e,new A.lgs(d,e,u)),$async$ejI)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejI,w)},
lbl(d){return A.oAi(d)},
oAi(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lbl=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.mbO(new A.ldS(u,d),new A.ldT(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lbl)
case 2:return B.ap(null,w)}})
return B.aq($async$lbl,w)},
oAz(d){return new A.lft(d)},
oHb(d){return new G.a5(new A.m4A(d),null)},
mbO(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mcE(x,i))
if(v==null)v=C.aD
return E.n1x(new A.mcF(e),g,v,u,w,i)}return E.aXE(u,new A.mcG(d,h,e,f,i),g,i)},
lrZ(d,e,f){var x,w,v,u,t=null,s=E.a3v(t,B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.bzR(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
oCo(d){var x,w,v,u,t,s,r=null,q="Zeiterfassung",p=d.a.c,o=p.w
p=new D.e(p.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q)
x=y.p
w=B.a([],x)
for(v=0;v<2;++v){u=A6.eL[v]
t=new D.e(d.a.c.b.b)
w.push(new B.N([t.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),t.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][u.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r))}s=E.na8(new A.lyu(d),o.a,p,w)
p=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=E.b0G(B.a([d.giB()],x),r,r,p)
return A.aos(d.jR(new A.lyv(s,d,o)),r,1136,!0,p)},
nRp(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qj(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Yj(E.ta(B.b6(AV.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lsn(d),!1,x,v),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new G.a5(new A.lso(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.D(B.a([x,w,E.Yj(E.ta(B.b6(AW.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),v,new A.lsp(d),!1,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oBM(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.ds(a5)
if(a5==null)a5=$.dq()
x=a6.c
x.toString
x=E.ds(x)
w=(x==null?$.dq():x).a
x=a6.a.c
v=x.Q
u=x.mp(v)
if(u.length===0)return E.bzT(a4,Ar.tA,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))
x=a6.a.c.pv(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nl(v),q=r.length,a5=a5.b.ch,p=w.w,o=y.R,n=w.x,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).nk(l)
j=a6.a.c
i=j.b.b
h=i===H.ao?"\u060c ":" \xb7 "
j=new D.e(i).aY(j.hp(v)[B.b5(l)-1])
j=B.a([new B.bQ(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaN(u),g=new B.mb(h,new A.lrE(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).fN(f[5])
a1=new D.e(a6.a.c.b.b).fN(f[1])
a2=a6.a.c
a3=a2.b.b===H.ao?"\u060c ":" \xb7 "
i.push(new E.a3s(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.c7(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.Hu(new A.bmu(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aY(f[1]-f[5]),a4,a5.u(p),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,!1,a4))}s.push(new E.a3p(new B.N(a4,new B.bQ(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),B.h(i,C.k,a4,C.b,C.j,0,C.c),!1,l,a4))}return E.nvZ(s,x,B5.dF,!0,new A.lrG(a6,v),y.k)},
oCw(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.aw(a0),B.aG(a0)+x,0,0,0,0)
w=d.a.c.hp(a0)
v=y.s
u=B.a([],v)
for(f=G.a_(e,0,f),t=J.P(f.a),f=f.b,s=new G.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.Y())
q=d.a.c.b.b
u.push(new D.e(q).gcs()[B.b5(r.b)-1]+" "+new D.e(q).aY(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gR()
f=(f==null?C.x:f).a_(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aD(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.ce[B.b5(o)-1]:new D.e(u).gcs()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.P(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Y())
r.push(new N.cG(l.a,l.b/60))}u=B.a([new N.dd(u,r)],y.E)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,E.nw0(v,180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lsT(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lsT=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.F)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mbO(new A.ltg(u,d),new A.lth(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lsT)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n1F(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lsT,w)},
ltC(d){return new A.ltQ(d)},
oBV(d){return new A.ltZ(d)},
lxy(d){var x=0,w=B.ar(y.H),v
var $async$lxy=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.aXE(null,new A.ly4(d),v,y.y),$async$lxy)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fc(H.bj)}return B.ap(null,w)}})
return B.aq($async$lxy,w)},
lqE(d,e,f,g,h,i,j){return new A.lrq(e,f,i,d,h,g,j)},
oCa(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.ds(i)
if(i==null)i=$.dq()
x=y.Y
w=A.lrZ(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.lx4(d),new A.lx6(d,i.a.fy)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.lqE(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gCU(),new A.lx7(j),K.ix,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lrZ(d,v,B.a([u,A.lqE(d,t,new A.lx8(d),new A.lx9(j),Bc.xq,s,y.i),A.lqE(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lxa(),new A.lxb(j),H.i9,j.b,y.aa),A.lqE(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lxc(d),new A.lxd(j),Bd.GT,j.c,y.y)],x))
i=d.a.c.b.b
s=E.a3v(n,B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,B.Q(E.nw9(new A.lxe(d),n,60,5,new A.lxf(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),1,t/60),n,n)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lxo(P.et())
p=A.lrZ(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.lvc(d,t),new A.lvd(d,t)],x))
o=A.lrZ(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.lve(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.aos(new G.a5(new A.lvf(w,q,o,r,p,d),n),n,1136,!0,E.b0G(B.a([d.giB()],u),n,n,x))},
niU(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.x:x).a_(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
elC(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dL(0)+new D.e(d.a.c.b.b).dL(e):new D.e(x.c.b.b).dL(e)},
oF1(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b0G(B.a([E.Yj(E.ta(B.b6(AL.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),x,d.gip(),!1,w,x),w),new G.cp(d.giB(),d.z)],y.p),x,x,v)
return A.aos(d.jR(new A.lOJ(d)),x,1136,!0,v)},
oDC(d,e,f,g){var x,w=null,v=new A.lFP(),u=B.d(e.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
u=E.a3v(B.d(e.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),u)
x=B.d(f.c,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.h(B.a([v.$2(u,E.a3v(B.d(f.d,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x)),v.$3$level(B.iy(e.xf(),d.x,w,w),f.xf(),g)],y.p),C.k,w,C.b,C.j,0,C.c)},
oEn(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lHQ(k),v),v.l("b7.E"))
w=d.c
w.toString
w=E.ds(w)
t=(w==null?$.dq():w).a
w=d.c
w.toString
w=E.ds(w)
s=(w==null?$.dq():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gR()
q=(w==null?C.x:w).a_(1)
w=new A.lHh(d,k,s,x,t)
v=C.i.G(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.w:t.x
n=y.p
o=F.D(B.a([new A.c5B(x,10*v,AG.nz),new F.at(1,C.R,B.d(p.toUpperCase(),AH.m9,m,m,m,m,m,m,m,m,s.at.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=d.a
if(x){v=v.c.b.b
v=D.aW(j.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
p=x?t.w:t.x
p=B.a([o,B.d(v,K.jh,m,m,m,m,m,m,m,m,s.r.u(p),m,m,m,m,m)],n)
if(x)p.push(B.d(d.a.c.c7(j.d)+A.niU(d)+new D.e(d.a.c.b.b).os(k.a),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))
else{if(r!=null){v=r.a
v=v[1]===H.ld&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
p.push(B.d(new D.e(v.b.b).l5(r,v.cZ(r.a[3])),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.y,m,m,m,m,m))}v=B.h(p,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jv(C.eJ)
l=O.ll(new A.lHR(w),d.a.c.a.e.$0(),l,y.k)}return new G.a5(new A.lHS(d,u,new A.lIg(x,d,q,u),x,E.b0J(B.h(B.a([v,l],n),C.k,m,C.cU,C.j,8,C.c),!0,AE.lc,m,m,m)),K.iN)},
oEJ(d){var x=$.dp(),w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
return new G.a5(new A.lKA(d,d.a.c.jc(w),d.a.c.hp(w)),null)},
oDQ(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.c7(e.d)
v=D.aW(e.b,d.a.c.b.b)
q=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.ds(t)
t=B.dk(r,r,(t==null?$.dq():t).a.x,r,C.kj,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r)}else t=r
t=B.d(v,r,r,r,r,r,r,r,r,r,t,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=p===x?B.J(r,r,r,I.fq0,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cV(B.J(r,r,u,E.uU(new B.a6(!0,new A.Hu(new E.Yf(u,C.n,r,r),new G.ay("today-plan-lead-"+x,q)),r),new A.lGb(d,e),!1,f,s,t,p),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.ay("plan-"+x,q))},
oL4(d){var x,w=C.A.lu(C.A.ca(d),B.f_("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mi(new B.nV(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mi(new B.nV(C.d.gb6(w)).gai(0))},
mZK(d){var x=0,w=B.ar(y.l),v
var $async$mZK=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o19(),$async$mZK)
case 3:v=new A.bRu(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZK,w)},
nln(d){return Aw.zH(new A.mdl(d),C.ac,null,C.ac,y.H)},
c_V:function c_V(d,e,f){this.c=d
this.d=e
this.a=f},
c0b:function c0b(){var _=this
_.e=_.d=$
_.c=_.a=null},
iF8:function iF8(d){this.a=d},
iF9:function iF9(d){this.a=d},
iFI:function iFI(d){this.a=d},
iFJ:function iFJ(d){this.a=d},
iKL:function iKL(d){this.a=d},
iKo:function iKo(d,e){this.a=d
this.b=e},
iKD:function iKD(){},
iHI:function iHI(d){this.a=d},
iHx:function iHx(d){this.a=d},
iHy:function iHy(d,e){this.a=d
this.b=e},
iHz:function iHz(d,e){this.a=d
this.b=e},
iHH:function iHH(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iK5:function iK5(){},
iGi:function iGi(d,e){this.a=d
this.b=e},
iGj:function iGj(d,e){this.a=d
this.b=e},
iHA:function iHA(d,e){this.a=d
this.b=e},
iHB:function iHB(d,e){this.a=d
this.b=e},
iHC:function iHC(d,e){this.a=d
this.b=e},
iHE:function iHE(d,e){this.a=d
this.b=e},
iHF:function iHF(d,e){this.a=d
this.b=e},
iHG:function iHG(d){this.a=d},
bYp:function bYp(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
iiY:function iiY(d,e){this.a=d
this.b=e},
ij2:function ij2(d,e){this.a=d
this.b=e},
iiQ:function iiQ(d,e){this.a=d
this.b=e},
iiM:function iiM(d,e){this.a=d
this.b=e},
iiI:function iiI(d,e){this.a=d
this.b=e},
iiB:function iiB(d,e){this.a=d
this.b=e},
iii:function iii(d,e){this.a=d
this.b=e},
iiC:function iiC(d,e,f){this.a=d
this.b=e
this.c=f},
iit:function iit(d){this.a=d},
iih:function iih(d,e){this.a=d
this.b=e},
kgz:function kgz(d){this.a=d},
lmA:function lmA(d){this.a=d},
lmy:function lmy(d){this.a=d},
lml:function lml(d){this.a=d},
lm6:function lm6(d){this.a=d},
llC:function llC(d){this.a=d},
llb:function llb(d){this.a=d},
lla:function lla(d,e){this.a=d
this.b=e},
ll8:function ll8(){},
ll7:function ll7(d,e){this.a=d
this.b=e},
lkr:function lkr(d,e){this.a=d
this.b=e},
ll9:function ll9(d){this.a=d},
lfN:function lfN(d){this.a=d},
lhf:function lhf(){},
liA:function liA(){},
liF:function liF(d){this.a=d},
ljH:function ljH(d){this.a=d},
lib:function lib(d){this.a=d},
ljI:function ljI(d){this.a=d},
ljJ:function ljJ(d){this.a=d},
lia:function lia(){},
ljK:function ljK(d,e){this.a=d
this.b=e},
li8:function li8(d){this.a=d},
ljL:function ljL(d,e){this.a=d
this.b=e},
li7:function li7(d){this.a=d},
ljN:function ljN(d){this.a=d},
ljO:function ljO(d,e){this.a=d
this.b=e},
lac:function lac(d,e){this.a=d
this.b=e},
lad:function lad(d,e,f){this.a=d
this.b=e
this.c=f},
l9P:function l9P(d,e,f){this.a=d
this.b=e
this.c=f},
lae:function lae(d,e){this.a=d
this.b=e},
l95:function l95(d){this.a=d},
l96:function l96(){},
l97:function l97(d,e,f){this.a=d
this.b=e
this.c=f},
l8L:function l8L(d,e,f){this.a=d
this.b=e
this.c=f},
l98:function l98(d,e){this.a=d
this.b=e},
l99:function l99(d,e){this.a=d
this.b=e},
laC:function laC(d){this.a=d},
lh0:function lh0(d,e){this.a=d
this.b=e},
lgP:function lgP(d,e){this.a=d
this.b=e},
lgr:function lgr(d){this.a=d},
lgg:function lgg(d,e){this.a=d
this.b=e},
lgs:function lgs(d,e,f){this.a=d
this.b=e
this.c=f},
lft:function lft(d){this.a=d},
ldT:function ldT(d,e){this.a=d
this.b=e},
ldu:function ldu(d,e){this.a=d
this.b=e},
ld0:function ld0(d,e,f){this.a=d
this.b=e
this.c=f},
lcn:function lcn(d,e){this.a=d
this.b=e},
lbE:function lbE(d,e){this.a=d
this.b=e},
lco:function lco(d,e){this.a=d
this.b=e},
lbD:function lbD(d,e){this.a=d
this.b=e},
lcp:function lcp(d,e){this.a=d
this.b=e},
lbC:function lbC(d,e){this.a=d
this.b=e},
lcq:function lcq(d,e){this.a=d
this.b=e},
lbA:function lbA(d,e){this.a=d
this.b=e},
ldS:function ldS(d,e){this.a=d
this.b=e},
ldv:function ldv(d,e){this.a=d
this.b=e},
ldw:function ldw(d,e,f){this.a=d
this.b=e
this.c=f},
ld1:function ld1(d){this.a=d},
m4A:function m4A(d){this.a=d},
bjG:function bjG(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mcF:function mcF(d){this.a=d},
mcE:function mcE(d,e){this.a=d
this.b=e},
mcG:function mcG(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mc7:function mc7(d,e){this.a=d
this.b=e},
mc8:function mc8(d){this.a=d},
lyu:function lyu(d){this.a=d},
lyv:function lyv(d,e,f){this.a=d
this.b=e
this.c=f},
lyc:function lyc(d,e,f){this.a=d
this.b=e
this.c=f},
lsn:function lsn(d){this.a=d},
lso:function lso(d,e){this.a=d
this.b=e},
lsp:function lsp(d){this.a=d},
lrG:function lrG(d,e){this.a=d
this.b=e},
lrE:function lrE(d){this.a=d},
ltQ:function ltQ(d){this.a=d},
lth:function lth(d,e){this.a=d
this.b=e},
ltg:function ltg(d,e){this.a=d
this.b=e},
lt3:function lt3(d,e){this.a=d
this.b=e},
ltZ:function ltZ(d){this.a=d},
ly4:function ly4(d){this.a=d},
lxJ:function lxJ(d){this.a=d},
lxK:function lxK(d){this.a=d},
lrq:function lrq(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lr9:function lr9(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lqV:function lqV(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lqK:function lqK(d,e){this.a=d
this.b=e},
lqU:function lqU(d,e,f){this.a=d
this.b=e
this.c=f},
lqL:function lqL(d,e){this.a=d
this.b=e},
lx4:function lx4(d){this.a=d},
lx6:function lx6(d,e){this.a=d
this.b=e},
lx7:function lx7(d){this.a=d},
luO:function luO(d,e){this.a=d
this.b=e},
lx8:function lx8(d){this.a=d},
lx9:function lx9(d){this.a=d},
luM:function luM(d,e){this.a=d
this.b=e},
lxa:function lxa(){},
lxb:function lxb(d){this.a=d},
luL:function luL(d,e){this.a=d
this.b=e},
lxc:function lxc(d){this.a=d},
lxd:function lxd(d){this.a=d},
luK:function luK(d,e){this.a=d
this.b=e},
lxe:function lxe(d){this.a=d},
lxf:function lxf(d){this.a=d},
luJ:function luJ(d,e){this.a=d
this.b=e},
lxo:function lxo(d){this.a=d},
lvc:function lvc(d,e){this.a=d
this.b=e},
lvd:function lvd(d,e){this.a=d
this.b=e},
lve:function lve(d){this.a=d},
lvf:function lvf(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVu:function aVu(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c9r:function c9r(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jGR:function jGR(d){this.a=d},
jGI:function jGI(d,e){this.a=d
this.b=e},
aUa:function aUa(d,e){this.c=d
this.a=e},
c0F:function c0F(){this.d=$
this.c=this.a=null},
iNL:function iNL(d){this.a=d},
iNn:function iNn(d){this.a=d},
iMT:function iMT(d,e){this.a=d
this.b=e},
iNo:function iNo(d){this.a=d},
iMS:function iMS(d,e){this.a=d
this.b=e},
iNp:function iNp(d){this.a=d},
iMR:function iMR(d,e){this.a=d
this.b=e},
lOJ:function lOJ(d){this.a=d},
lNG:function lNG(d){this.a=d},
lMY:function lMY(d){this.a=d},
lMZ:function lMZ(d,e){this.a=d
this.b=e},
lN_:function lN_(d,e){this.a=d
this.b=e},
lLI:function lLI(){},
lLJ:function lLJ(d){this.a=d},
lN0:function lN0(d){this.a=d},
lN2:function lN2(d,e){this.a=d
this.b=e},
lN3:function lN3(d){this.a=d},
lLH:function lLH(d){this.a=d},
lN4:function lN4(d){this.a=d},
lN5:function lN5(d,e){this.a=d
this.b=e},
lLF:function lLF(d,e){this.a=d
this.b=e},
lN6:function lN6(d,e){this.a=d
this.b=e},
lN7:function lN7(d,e,f){this.a=d
this.b=e
this.c=f},
lLD:function lLD(d){this.a=d},
lLE:function lLE(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lO5:function lO5(){},
lFP:function lFP(){},
lHQ:function lHQ(d){this.a=d},
lIg:function lIg(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIS:function lIS(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIq:function lIq(d){this.a=d},
lIr:function lIr(d){this.a=d},
lHh:function lHh(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lHR:function lHR(d){this.a=d},
lHS:function lHS(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lKA:function lKA(d,e,f){this.a=d
this.b=e
this.c=f},
lKq:function lKq(d){this.a=d},
lKr:function lKr(d){this.a=d},
lGb:function lGb(d,e){this.a=d
this.b=e},
Hu:function Hu(d,e){this.c=d
this.a=e},
bmu:function bmu(d,e){this.c=d
this.a=e},
jNG:function jNG(d){this.a=d},
c5B:function c5B(d,e,f){this.c=d
this.d=e
this.a=f},
ci2:function ci2(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
VT:function VT(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ds_:function ds_(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
iyF:function iyF(){},
drO:function drO(d,e,f){this.c=d
this.d=e
this.a=f},
ixV:function ixV(d,e,f){this.a=d
this.b=e
this.c=f},
brC:function brC(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m0x:function m0x(){},
m0e:function m0e(d){this.a=d},
m_N:function m_N(d){this.a=d},
m_O:function m_O(d){this.a=d},
m_Q:function m_Q(d){this.a=d},
m1c:function m1c(d,e){this.a=d
this.b=e},
lZQ:function lZQ(d){this.a=d},
lZo:function lZo(d){this.a=d},
lZr:function lZr(d){this.a=d},
lZq:function lZq(d){this.a=d},
lZp:function lZp(d){this.a=d},
eed:function eed(d){this.a=d},
aTm:function aTm(d,e){this.d=d
this.a=e},
bRu:function bRu(d,e){this.c=d
this.a=e},
ee6:function ee6(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kOI:function kOI(d){this.a=d},
kOJ:function kOJ(d){this.a=d},
kOK:function kOK(d){this.a=d},
kOG:function kOG(d){this.a=d},
kOH:function kOH(d){this.a=d},
kOF:function kOF(d,e){this.a=d
this.b=e},
kOE:function kOE(d){this.a=d},
kOD:function kOD(d){this.a=d},
mdl:function mdl(d){this.a=d},
cmC:function cmC(d,e){this.c=d
this.a=e},
aos(d,e,f,g,h){return new E.ND(d,h,e,g,f,null)},
na6(d,e,f,g,h,i,j){return new E.RI(g,i,j,d,h,!0,e,null,null,f,null)}},I,E,R,A5,X,Au,Av,Aw,D,O,Ax,Ay,K,Az,AA,P,A_,AB,S,H,AC,Q,A6,A0,AD,A7,A1,AE,AF,AG,AH,A8,AI,N,AJ,AK,Y,T,AL,AM,AN,AO,A9,AP,AQ,Aa,AR,AS,L,F,M,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,Ab,B2,B3,Ac,B4,B5,B6,B7,A2,Ad,A3,B8,B9,Ba,Bb,Bc,Bd,Be,Bf
J=c[1]
B=c[0]
C=c[2]
Z=c[133]
Ae=c[1054]
Af=c[1055]
Ag=c[1056]
Ah=c[1057]
A4=c[372]
U=c[615]
G=c[362]
Ai=c[1065]
Aj=c[1073]
V=c[1070]
Ak=c[1076]
Al=c[1071]
Am=c[1075]
An=c[1062]
Ao=c[409]
Ap=c[793]
Aq=c[1068]
Ar=c[1079]
As=c[457]
W=c[361]
At=c[1027]
A=a.updateHolder(c[38],A)
I=c[1100]
E=c[64]
R=c[692]
A5=c[184]
X=c[420]
Au=c[739]
Av=c[599]
Aw=c[355]
D=c[246]
O=c[241]
Ax=c[185]
Ay=c[307]
K=c[991]
Az=c[326]
AA=c[383]
P=c[192]
A_=c[280]
AB=c[222]
S=c[331]
H=c[988]
AC=c[353]
Q=c[221]
A6=c[994]
A0=c[285]
AD=c[993]
A7=c[178]
A1=c[211]
AE=c[1023]
AF=c[356]
AG=c[1020]
AH=c[1021]
A8=c[1022]
AI=c[750]
N=c[348]
AJ=c[999]
AK=c[171]
Y=c[330]
T=c[373]
AL=c[1019]
AM=c[997]
AN=c[1050]
AO=c[1044]
A9=c[255]
AP=c[895]
AQ=c[625]
Aa=c[315]
AR=c[1011]
AS=c[210]
L=c[365]
F=c[360]
M=c[382]
AT=c[276]
AU=c[237]
AV=c[1015]
AW=c[1016]
AX=c[229]
AY=c[1088]
AZ=c[202]
B_=c[1007]
B0=c[1008]
B1=c[320]
Ab=c[1032]
B2=c[1024]
B3=c[1037]
Ac=c[273]
B4=c[1030]
B5=c[638]
B6=c[865]
B7=c[1039]
A2=c[1040]
Ad=c[1043]
A3=c[1041]
B8=c[1042]
B9=c[219]
Ba=c[163]
Bb=c[1045]
Bc=c[1046]
Bd=c[1047]
Be=c[173]
Bf=c[1002]
A.cDO.prototype={
h(d){var x,w=this,v=null,u=E.ds(d)
u=E.zb(B.a([null,(u==null?$.dq():u).x2],y.L))
x=w.w
return N.bC(v,!1,new A.f0T(w),x,v,!0,v,!1,v,v,!1,v,!0,C.r,!1,u,v,v,new A.f0U(w,w.x),v,L.hG,x,v,v,v,v,v,v)}}
A.cCY.prototype={
h(d){var x=this,w=null,v=E.ds(d)
v=E.zb(B.a([null,(v==null?$.dq():v).x2],y.L))
return N.bC(w,!1,new A.eZs(x),x.w,w,!0,w,!1,w,w,!1,w,!0,C.r,!1,v,w,w,new A.eZt(x,x.x),w,L.ad,!1,w,w,w,w,w,w)}}
A.bqK.prototype={
h(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h=E.ds(d)
if(h==null)h=$.dq()
x=h.a
w=j.c
v=new Ay.w(B.a([j.x,h.x2],y.L),w)
u=w.k(0,C.G)
t=w.k(0,C.T)
s=v.gO()
if(s==null)s=x.w.C(0)
r=N.j8(E.mW(d,v.gig()).a,!1,L.ab)
q=N.ml(E.mW(d,v.gig()).a,!1,L.ab)
p=E.HN(v,1/0,1/0,56)
w=E.uJ(v,w,s,t?B.dI(x.w.C(0.05),s):s)
o=v.V(d.q(y.I).w)
if(o==null){o=d.q(y.u)==null?0:16
o=new B.K(o,8,o,8)}n=y.p
m=B.a([],n)
if(u)l=x.y
else{l=v.gP()
if(l==null)l=x.w}l=h.b.x.u(l)
k=v.gH()
l=k==null?l:l.I(k)
n=B.a([F.bo(j.d,i,i,i,i,l,i,i,i)],n)
m.push(F.R(B.h(n,C.v,i,C.b,C.f,0,C.c),1))
m.push(AA.aY)
m.push(j.w)
return A5.lr(i,F.D(m,C.h,i,C.b,C.j,0,i,i),w,p,q,i,r,i,i,i,i,o,i,i,i)}}
A.c_V.prototype={
p(){return new A.c0b()}}
A.c0b.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dF(w,C.cJ,C.bF),$.a4())}return v},
m(){var x=this.gee(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ciM(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jF(u.d).length===0)return E.bzT(v,An.xc,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.ds(u)
if(x==null)x=$.dq()
u=w.a
return new O.qL(u.c.a.c,u.d,new A.iF8(x),new A.iF9(w),K.lu,v)},
ciN(){return new AS.t8(new A.iFI(this),new A.iFJ(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.iKL(this),null,this.a.c.a.c,null)}}
A.bYp.prototype={
h(d){var x,w,v=this,u=null,t=E.ds(d)
if(t==null)t=$.dq()
x=v.c.fN(v.e)
w=v.d
return B.J(u,!0,u,E.uU(u,new A.iiY(v,d),!1,!1,u,B.d(w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(x,u,u,u,u,u,u,u,u,u,t.b.ch.u(t.a.w),u,u,u,u,u)),!1,u,u,u,u,u,!0,u,!1,u,u,u,u,u,u,u,u,u,u,u,u,u,w,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,C.o,x)}}
A.bjG.prototype={
h(d){var x,w,v,u,t,s,r,q,p=null,o=E.ds(d)
if(o==null)o=$.dq()
x=o.a
w=o.d
v=w.a.hJ(Av.aq)
u=this.c
t=u?0:-48
s=this.d
r=s?0:-48
q=x.r.C(0.7)
w=w.b
if(w==null)w=1
t=B.dJ(r,new B.ad(new F.bm(x.c,p,p,p,new Z.pF(B.fo(new B.aj(v,v)),new B.au(q,w,C.O,-1))),C.S,p,p),p,p,0,0,t,p)
w=u?4:0
return B.ea(new B.ac(C.N,p,C.a0,C.C,B.a([t,new B.n(new B.K(0,w,0,s?4:0),this.e,p)],y.p),p),C.m,p)}}
A.aVu.prototype={
p(){return new A.c9r(this.$ti.l("c9r<1>"))}}
A.c9r.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nwh(t,w.e,new A.jGR(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aUa.prototype={
p(){return new A.c0F()}}
A.c0F.prototype={
gc3(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dp()
v=O.uk(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc3()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bx(new A.iNL(this),null,this.gc3(),null)}}
A.Hu.prototype={
h(d){return B.b8(B.Q(B.bt(this.c,B7.Ld),null,null),24,null)}}
A.bmu.prototype={
h(d){var x=null,w=E.ds(d),v=(w==null?$.dq():w).a,u=C.q.a5(C.d.ei(H.bh,new A.jNG(this)),3)
A:{if(0===u){w=v.as
break A}if(1===u){w=v.ay
break A}w=v.CW
break A}return B.b8(new B.ad(new F.bm(w,x,x,x,new Z.pF(C.nE,new B.au(v.r,1,C.O,-1))),C.S,x,x),14,x)}}
A.c5B.prototype={
h(d){var x,w,v,u=null,t=E.ds(d),s=(t==null?$.dq():t).a
if(N.bS(d)!==L.ab)t=C.ac
else{t=E.ds(d)
t=N.j8((t==null?$.dq():t).Q.b,!1,L.ab)}x=this.d
w=this.c
v=w?s.as:s.e
return A5.lr(u,u,u,u,C.aJ,new B.ai(v,u,A0.e4(w?s.ax:s.r,-1,C.O,1),u,u,u,u,C.V),t,u,x,u,u,u,u,u,x)}}
A.ci2.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.ds(d)
if(q==null)q=$.dq()
x=q.b
w=s.d
v=s.e
u=q.a.x
t=y.p
return E.b0J(B.h(B.a([F.D(B.a([B.b6(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new F.at(1,C.R,B.d(w.toUpperCase(),r,r,r,r,r,r,r,r,r,x.at.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.d.d5(A4.a6),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),!1,r,s.f,w+", "+v,r)}}
A.VT.prototype={
xg(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.P(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Y())
r.push(t.b.$1(t.a<x.length-1))}return E.bzR(r,null,s)},
xf(){return this.xg(!0)},
h(d){var x=null,w=B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.h(B.a([E.a3v(B.d(this.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),w),this.xg(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.ds_.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.ds(a9)
if(a8==null)a8=$.dq()
x=a8.a
w=$.dp()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.iyF())
s=t<=0?60:C.i.a3(N.Tu(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b
p=x.x
o=B.d(r.aY(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.ch.u(p),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=G.a_(u,0,y.S),l=J.P(u.a),u=u.b,k=new G.a0(l,u),j=y.O,q=q.at,i=this.e,h=x.w,g=r.a===H.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.Y())
a0=d.a
a1=d.b
d=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
d=r.gcs()[B.b5(d)-1]
a2=r.aY(a1)
a3=""+a0
a4=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a5=(g?H.ce[B.b5(a5)-1]:r.gcs()[B.b5(a5)-1])[0]}else{a5=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a5=g?H.ce[B.b5(a5)-1]:r.gcs()[B.b5(a5)-1]}a6=B.U(B.an(v),B.aw(v),B.aG(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.br(1,C.a9,new A.drO(a1/s,a4,new G.ay("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.yt(a6.a===f&&a6.b===e&&a6.c===w?h:p,0),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new G.ay("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.br(1,C.a9,new B.dj(new B.fZ(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.b0J(B.h(B.a([o,F.R(F.D(m,C.k,A2.AK,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),!1,K.iO,a7,a7,a7)}}
A.drO.prototype={
h(d){var x=null,w=E.ds(d),v=(w==null?$.dq():w).a
return B.Q(new B.u(14,x,new G.a5(new A.ixV(this,v,this.d?AK.rL(v.cx,B.a([v.e],y.Z),3.1):v.as),x),x),x,x)}}
A.brC.prototype={
gfh(){var x=this.d
return x===$?this.d=Ax.zK(new A.m0x()):x},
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
return B.ae(E.aXE(null,new A.m0e(r),p,y.y),$async$cI)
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
bw(d){return this.bmE(d)},
bmE(d){var x=0,w=B.ar(y.H),v,u=this,t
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
du(d){return this.cHn(d)},
cHn(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===H.d7){v=v.as
v=(v==null?w:v.ghY())===!0&&x.a.c.jy()}else v=u
else v=u
else v=u
if(v){AB.wr()
v=x.gfh()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n1F(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ed(){var x=0,w=B.ar(y.H),v=this,u
var $async$ed=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bw(H.bj),$async$ed)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fc(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ed,w)},
i8(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=H.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new S.bV([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.m1c(q,u),p,C.ap,p,!0,p))}w.push(new S.bV(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.ltC(q),p,C.ap,p,!0,p))
w.push(new S.bV(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.gip(),p,C.ap,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.et()
w.push(new S.bV(t,p,p,q.gic(),p,C.ap,A_.ie(s,new B.cH(C.cT,!P.et(),!1,!1,r,C.aO),!0),!0,p))}E.o5A(w,x,o)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Yj(E.ta(B.b6(U.h4,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+A_.ie(w,new B.cH(C.fa,!P.et(),!1,!1,v,C.aO),!0)
v=E.Yj(E.ta(B.b6(AD.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x,!1,v,t),v)
r=v}return r},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.na7(E.k5(B.d(N.T(v).ghV(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B2.v9,!1,t,s.gdV(),t),R.awB,x,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cji)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bx(new A.lZQ(this),null,this.a.c,null)}}
A.eed.prototype={
h(d){var x,w=null,v=E.ds(d)
if(v==null)v=$.dq()
x=v.a
return B.J(w,w,w,F.D(B.a([B.b8(new B.ad(new F.bm(x.as,w,w,w,I.bak),C.S,B.Q(B.b6(B0.r7,w,w,x.at,w,w,w,w,w,w,w,18,w,w),w,w),w),36,w),new F.at(1,C.R,B.d("STINT",w,w,w,w,w,w,w,w,w,v.b.d,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aTm.prototype={
h(d){return new B.a6(!0,E.n9Z(A.oL4(this.d),null,36,null),null)}}
A.bRu.prototype={
p(){return new A.ee6(new B.al(null,y.t))}}
A.ee6.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=O.uz(x,v.a.c,$.obm())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bx(new A.kOI(this),null,this.gfw().b,null)}}
A.cmC.prototype={
p(){var x=null,w=y.z
return new A.brC(new F.cC(M.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["a3s(A)","~(k0)","RG(c)","A(ha)","~()","bX<~>()","eC(c,C)","bqK(c,Z<V>,b?)","a5()","Yh<~>(b(c))","b9(c,cC,~()?)","a5(c,b?)","kd<l>(c,C)","kc<a8?>(c,b?)","ND(c)","aoq(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b0O()","bjG(c,x)","~(en)","b0Z(c,cm)","b0K(c)","fg(c)","~(el)","~(ek)","hu(c,C)","hn(c,b?)","b0X(c,~(~()))","aUa(c)","~(ew?)","~(eT)","l(ef)","~(ef)","l(r,ff)","VT(c,iF<aX>)","~(bV)","CX(c)","a3w(b)","aoi(c,b?)","Yi(dD)","hu(c)"])
A.f0U.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.f0T.prototype={
$3(d,e,f){var x=null
return A.nS6(x,new E.bAc(e,x,x),x,e,x,x,this.a.d)},
$S:z+7}
A.eZt.prototype={
$0(){return this.b.$1(!this.a.w)},
$S:0}
A.eZs.prototype={
$3(d,e,f){var x=null,w=this.a
return A.nS6(x,new E.Yf(w.w,e,x,x),x,e,x,x,w.d)},
$S:z+7}
A.iF8.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e.toUpperCase(),x,x,x,x,x,x,x,x,x,w.b.at.u(w.a.x),C.a1,x,x,x,x)},
$S:59}
A.iF9.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?L.cg:L.f0
x=v.cZ(x)
v=t[0]
return E.oho(null,e.c,x,w,t[3],u,v)},
$S:z+15}
A.iFI.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.iFJ.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.D(B.a([F.R(E.NG(!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),E.ta(At.qd,x,f,!1,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+10}
A.iKL.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.iKo(x,v),null,v,null)},
$S:12}
A.iKo.prototype={
$2(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=null,g="Task details",f="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",e="Estimate (minutes)",d="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a0="Sch\xe4tzung (Minuten)",a1="Priority",a2="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a3="Priorit\xe4t",a4=this.a,a5=this.b,a6=a4.a.c.a.c.jF(a5.b.a),a7=a4.a.c.a.c,a8=a7.x===H.h8,a9=a5.b,b0=a5.c?a5.jl(new D.e(a7.b.b)):C.dE,b1=new A.iKD()
a7=B.d(new D.e(a4.a.c.a.c.b.b).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)
a7=E.b0G(C.aD,N.T(b2).gdw(),a4.giv(),a7)
if(a8)x=a4.ciN()
else{x=a4.a.c.c
x.toString
w=P.et()
w=A_.ie(x,new B.cH(C.cT,!P.et(),!1,!1,w,C.aO),!0)
x=a5.ghY()?a4.a.c.gic():h
w=E.Yj(E.Az(!1,B.d(new D.e(a4.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),Aq.pl,!1,h,x),w)
x=w}w=a4.a.c.a.c
v=w.b.b
u=new D.e(v).j(g,f,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
t=y.p
v=B.a([E.na8(new A.iHx(a4),w.x.a,u,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),B.d(new D.e(v).pL(a6.length),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h)],t))],t)
if(a8)v.push(a4.ciM())
else{w=E.f0Y(B.d(a9.a,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),R.a6K)
u=new D.e(a4.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.NG(!1,a4.gee(),!0,h,b0.v(0,"title"),h,h,h,h,h,h,u,h,1,h,!1,new A.iHy(a4,a5),h,h,h,h,h)
s=new D.e(a4.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
s=E.NG(!1,a4.giP(),!0,h,h,h,h,h,h,h,h,s,h,7,3,!1,new A.iHz(a4,a5),h,h,h,h,h)
r=new D.e(a4.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
q=B.U(2020,1,1,0,0,0,0)
p=B.U(2040,12,31,0,0,0,0)
p=E.nw7(b0.v(0,"due"),q,r,p,a5.gqJ(),a9.f)
r=new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0)
q=b0.v(0,"estimate")
o=C.q.G(a9.r,5,480)
q=b1.$3$error(r,new B.a7(C.F,h,h,new B.u(220,h,E.nwd(480,5,new A.iHA(a5,a9),new D.e(a4.a.c.a.c.b.b).j(e,d,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a0),5,o),h),h),q)
o=a4.a.c.a.c.b.b
r=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
o=new D.e(o).j(a1,a2,"\u512a\u5148\u5ea6",a3)
n=B.a([],y.K)
for(m=y.q,l=0;l<3;++l){k=K.j5[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.NE(k,new B.N([j.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),j.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),j.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][k.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m))}r=b1.$2(r,E.nwj(new A.iHB(a5,a9),n,o,a9.w,y.j))
o=new D.e(a4.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
n=B.a([],t)
for(m=a9.x.a,l=0;l<3;++l){i=H.hR[l]
j=new D.e(a4.a.c.a.c.b.b)
n.push(new E.bzP(new B.N([j.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),j.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),j.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][i.a],h,h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m.k(0,i),new A.iHC(a5,i),h))}o=b1.$2(o,new B.a7(C.F,h,h,Aa.hX(n,M.av,C.w,8,8),h))
n=a4.a.c.a.c.b.b
m=a9.z
n=B.a([new A.cCY(B.d(new D.e(n).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),a9.y,new A.iHE(a5,a9),h),new A.cDO(B.d(new D.e(n).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),h,h,h,h,h,h,h,h,h,h,h,h,h,h,h),m,new A.iHF(a5,a9),h)],t)
if(m){m=a4.a.c.a.c.b.b
n.push(new A.bYp(new D.e(m),new D.e(m).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a9.Q,!1,new A.iHG(a5),h))}C.d.D(v,B.a([new B.a7(C.F,h,h,w,h),u,s,new G.a5(new A.iHH(a4,b0,a9,a5),h),p,q,r,o,E.bzR(n,h,h)],t))}return F.pM(!1,A.aos(B.h(v,C.k,h,C.b,C.j,24,C.c),x,720,!0,a7),new A.iHI(a4),y.X)},
$S:z+13}
A.iKD.prototype={
$3$error(d,e,f){var x=null,w=f!=null,v=B.a([new B.a6(!0,new E.Ej(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,w,x),x),e],y.p)
if(w)v.push(new E.Ia(x,f,x,x,x))
return B.h(v,C.k,x,C.b,C.j,0,C.c)},
$2(d,e){return this.$3$error(d,e,null)},
$S:372}
A.iHI.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.iHx.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.lo[d]
x.W()
return null},
$S:2}
A.iHy.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHz.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHH.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=null,j=e.b
if(j>=560){x=B.S(d,C.z)
x=x==null?k:x.gR()
w=(x==null?C.x:x).a_(1)<1.5}else w=!1
if(w)j=(j-16)/2
v=new A.iK5()
x=l.b
u=x.v(0,"project")
t=l.a
s=new D.e(t.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
r=l.c
q=y.s
p=B.a([],q)
for(o=0;o<3;++o)p.push(H.bh[o].a)
n=l.d
m=y.N
p=v.$2(u,E.na1(t.a.c.a.c.gkX(),k,s,new A.iGi(n,r),p,r.d,m))
x=x.v(0,"assignee")
s=t.a.c.a.c.b.b
u=new D.e(s).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
s=new D.e(s).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
q=B.a([],q)
for(o=0;o<5;++o)q.push(H.bS[o].a)
return F.bd(M.L,B.a([new B.u(j,k,p,k),new B.u(j,k,v.$2(x,E.na1(t.a.c.a.c.gkU(),s,u,new A.iGj(n,r),q,r.e,m)),k)],y.p),M.av,C.w,M.L,24,16,k)},
$S:z+6}
A.iK5.prototype={
$2(d,e){var x=null
return d==null?e:B.h(B.a([e,new E.Ia(x,d,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
$S:926}
A.iGi.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iGj.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iHA.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oD(C.i.a3(d))
x.W()}},
$S:91}
A.iHB.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d)
x.W()
return null},
$S:z+18}
A.iHC.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iHE.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d)
x.W()
return null},
$S:23}
A.iHF.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iHG.prototype={
$1(d){var x=this.a
x.b=x.b.oI(d)
x.W()
return null},
$S:2}
A.iiY.prototype={
$0(){return this.blH()},
blH(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new N.ew(C.q.ct(o,60),C.q.a5(o,60),0)
o=new A.ij2(q,p)
u=v.b
t=y.G
x=B.a2(u,C.aa,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.n1x(o,u,B.a([new B.aI(new A.iiB(q,p),null)],y.p),null,s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.aXE(null,new A.iiC(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.r.$1(r.a*60+r.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.ij2.prototype={
$1(d){return new A9.fg(new A.iiQ(this.a,this.b),null)},
$S:7}
A.iiQ.prototype={
$2(d,e){var x=this.a
return E.nwp(this.b.d,new A.iiM(x,e),x.a)},
$S:z+26}
A.iiM.prototype={
$1(d){if(d!=null)this.b.$1(new A.iiI(this.a,d))},
$S:z+28}
A.iiI.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.iiB.prototype={
$1(d){var x=null
return E.Az(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.iii(this.a,d))},
$S:z+35}
A.iii.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x)
return null},
$S:0}
A.iiC.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.b0N(B.a([E.RF(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.iit(d)),E.Az(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.iih(this.a,d))],y.p),u,!1,x,v)},
$S:z+2}
A.iit.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.iih.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x)
return null},
$S:0}
A.kgz.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d))},
$S:4}
A.lmA.prototype={
$1(d){var x=this.a.f.gbd()
return x==null?null:x.iS()},
$S:96}
A.lmy.prototype={
$1(d){return A.nln(new A.lml(this.a))},
$S:103}
A.lml.prototype={
$1(d){var x=this.a
return new B.bx(new A.lm6(x),null,x.a.c,null)},
$S:139}
A.lm6.prototype={
$2(d,e){return new G.a5(new A.llC(this.a),null)},
$S:z+11}
A.llC.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.ll7(w,x),new A.ll8(),new A.ll9(w),new A.lla(w,x),462,new A.llb(w),v,null,y.N)},
$S:z+12}
A.llb.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.lla.prototype={
$1(d){var x=this.a
return x.gfh().rF(A.oBa(x),this.b)},
$S:7}
A.ll8.prototype={
$1(d){return E.na3(d,null,y.H)},
$S:z+9}
A.ll7.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new G.a5(new A.lkr(e,x),null),this.b)},
$S:85}
A.lkr.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_V(this.b,x,new G.ay(x,y.O))}return x},
$S:10}
A.ll9.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.b0G(C.aD,v,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===K.eq&&t.gjo().length!==0
x=B.b6(B_.v4,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.aos(A.oHb(AT.oY(E.bzT(v,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),w),!1,!1,!1,t)),v,1040,!1,s)},
$S:z+14}
A.lfN.prototype={
$0(){return A.nQX(this.a)},
$S:0}
A.lhf.prototype={
$1(d){return d.lm()},
$S:z+1}
A.liA.prototype={
$2(d,e){var x=null
return E.nw3(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.liF(e),!0)},
$S:312}
A.liF.prototype={
$1(d){return this.a.$0()},
$S:3}
A.ljH.prototype={
$1(d){var x=this.a.a.c
new A.lib(d).$1(x.c)
x.W()
return null},
$S:1}
A.lib.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.ljI.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.ljJ.prototype={
$0(){var x=this.a.a.c
new A.lia().$1(x.c)
x.W()
return null},
$S:0}
A.lia.prototype={
$1(d){return d.a=K.fn},
$S:z+1}
A.ljK.prototype={
$0(){var x=this.a.a.c
new A.li8(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.li8.prototype={
$1(d){return d.d=d.d.dX(B.cu([this.a],y.X))},
$S:z+1}
A.ljL.prototype={
$0(){var x=this.a.a.c
new A.li7(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.li7.prototype={
$1(d){return d.e=d.e.dX(B.cu([this.a],y.X))},
$S:z+1}
A.ljN.prototype={
$0(){return this.a},
$S:z+16}
A.ljO.prototype={
$2(d,e){var x=this.a,w=x[e]
x=x.length-1
return new A.bjG(e===0,e===x,A.ozX(this.b,w,e<x),new G.ay("task-frame-row-"+w.a,y.O))},
$S:z+17}
A.lac.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.lad.prototype={
$0(){var x=this.a,w=this.b
return A.bq5(x,w,new A.l9P(x,w,this.c))},
$S:0}
A.l9P.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.lae.prototype={
$0(){return A.nQL(this.a,this.b)},
$S:0}
A.l95.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+3}
A.l96.prototype={
$1(d){return d.y},
$S:z+3}
A.l97.prototype={
$0(){var x=this.a,w=this.b
return A.bq5(x,w,new A.l8L(x,w,this.c))},
$S:0}
A.l8L.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l98.prototype={
$0(){return A.ejI(this.a,this.b)},
$S:0}
A.l99.prototype={
$0(){return A.nQL(this.a,this.b)},
$S:0}
A.laC.prototype={
$2(d,e){var x=this.a
return E.Yj(E.ta(Ap.nT,null,e.e,!1,x,null),x)},
$S:z+19}
A.lh0.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oL(this.b),u=w.gfh(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n1F(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lgP(w,v))},
$S:0}
A.lgP.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lgr.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=B.a([],y.p)
for(x=G.a_(H.bh,0,y.P),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.a;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Y())
t.a=null
r=t.a=s.b
p.push(new E.a3s(new B.N(D.aW(r.b,u.a.c.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,new A.Hu(new A.bmu(r.a,q),q),q,new A.lgg(t,d),!1,s.a<2,q))}return E.bzR(p,q,q)},
$S:z+20}
A.lgg.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aR(x.a)
return null},
$S:0}
A.lgs.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.lft.prototype={
$0(){return A.lbl(this.a)},
$S:9}
A.ldT.prototype={
$1(d){return new A9.fg(new A.ldu(this.a,this.b),null)},
$S:z+21}
A.ldu.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.ld0(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:125}
A.ld0.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
w=e.b/(x==null?C.x:x).a_(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.d)
for(q=y.n,p=0;p<3;++p){o=K.iX[p]
n=new D.e(x.a.c.b.b)
r.push(new E.BK(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.f0A(r,u,new A.lcn(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.x)
for(m=y.D,p=0;p<3;++p){o=K.j0[p]
l=new D.e(x.a.c.b.b)
n.push(new E.BK(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.f0A(n,u,new A.lco(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=E.na0(j,j,l.gkX(),r,new A.lcp(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bS[p].a)
return F.bd(M.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.na0(j,j,x.a.c.gkU(),l,new A.lcq(t,q),n,j,t.d,k),j)],y.p),M.av,C.w,M.L,16,24,j)},
$S:z+6}
A.lcn.prototype={
$1(d){return this.b.$1(new A.lbE(this.a,d))},
$S:z+22}
A.lbE.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lco.prototype={
$1(d){return this.b.$1(new A.lbD(this.a,d))},
$S:z+23}
A.lbD.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lcp.prototype={
$1(d){return this.b.$1(new A.lbC(this.a,d))},
$S:17}
A.lbC.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lcq.prototype={
$1(d){return this.b.$1(new A.lbA(this.a,d))},
$S:17}
A.lbA.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ldS.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.RF(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.ldv(w,d)),E.Az(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.ldw(this.a,w,d))],y.p)},
$S:187}
A.ldv.prototype={
$0(){A.nQX(this.a)
this.b.$0()},
$S:0}
A.ldw.prototype={
$0(){var x=this.b.a.c
new A.ld1(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.ld1.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.m4A.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.C(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+24}
A.mcF.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+39}
A.mcE.prototype={
$1(d){return this.a.aR(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcG.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mc7(d,u.e))
if(r==null)r=C.aD
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.y)
w=B.a([],y.p)
v=J.cw(r)
if(v.gag(r)>1)C.d.D(w,v.qh(r,v.gag(r)-1))
w.push(E.RF(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,new A.mc8(d)))
if(v.gf8(r))w.push(v.gb6(r))
return E.b0N(w,x,!1,t,s)},
$S:z+2}
A.mc7.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mc8.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lyu.prototype={
$1(d){var x=this.a.a.c
x.w=A6.eL[d]
x.W()
return null},
$S:2}
A.lyv.prototype={
$0(){return new G.a5(new A.lyc(this.a,this.b,this.c),null)},
$S:z+8}
A.lyc.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.D(B.a([F.R(i,1),new B.u(280,n,A.nRp(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nRp(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.ds(m)
x=(m==null?$.dq():m).b
m=h.c
m.toString
m=E.ds(m)
if(m==null)m=$.dq()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=AX.vd(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.x:i).a_(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn7()
q=E.nwb(n,s,n,u.b,n,new D.e(i).pu(w,v),160*C.i.G(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel").toUpperCase(),n,n,n,n,n,n,n,n,n,x.at.u(m.a.x),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aY(v),n,n,n,n,n,n,n,n,n,x.r,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oZ(w,v),n,n,n,n,n,n,n,n,n,x.y,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.D(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oCw(h,h.a.c.Q))
i=A.ltC(h)
m.push(E.Az(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),X.el,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oBM(h,l)
m=l?F.D(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.oxT(h)
if(m==null){m=B.a([new A1.hI(A.nPn(h),150,8,n),A.nP2(h)],k)
if(o!=null)m.push(o)
m.push(A.nOJ(h,220))}else{i=B.aL(A.nPn(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A1.hI(i,150,8,n),new A1.hI(B.a([A.nP2(h),A.nOJ(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lsn.prototype={
$0(){return this.a.a.c.jV(-1)},
$S:0}
A.lso.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.ds(p)
x=(p==null?$.dq():p).b.z
p=this.b
w=B.bf(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=AZ.ks(r,w,v,u==null?C.x:u)
q=q.a.c
s=new D.e(q.b.b).p6(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:100}
A.lsp.prototype={
$0(){return this.a.a.c.jV(1)},
$S:0}
A.lrG.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:113}
A.lrE.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.ltQ.prototype={
$0(){return A.lsT(this.a)},
$S:9}
A.lth.prototype={
$1(d){return new A.aUa(this.a.a.c,this.b)},
$S:z+27}
A.ltg.prototype={
$1(d){var x=null
return B.a([E.Az(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),X.el,!1,x,new A.lt3(this.a,d))],y.p)},
$S:192}
A.lt3.prototype={
$0(){var x=this.a.gbd()
x=x==null?null:x.a.c.oy(x.gc3())
if(x===!0)this.b.$1(!0)},
$S:0}
A.ltZ.prototype={
$0(){return A.lxy(this.a)},
$S:9}
A.ly4.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b0N(B.a([E.RF(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lxJ(d)),E.Az(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lxK(d))],y.p),x,!0,x,v)},
$S:z+2}
A.lxJ.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.lxK.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.lrq.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t),r=B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),q=u.$1(t),p=x.d,o=p.c
o.toString
o=E.ds(o)
return B.J(w,!0,w,E.uU(w,new A.lr9(t,p,v,x.e,u,x.f,x.r),!1,d,w,r,B.d(q,w,w,w,w,w,w,w,w,w,(o==null?$.dq():o).b.y,w,w,w,w,w)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:233}
A.lr9.prototype={
$0(){return this.blP()},
blP(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.ae(A.mbO(new A.lqU(p,u,r),new A.lqV(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lqV.prototype={
$1(d){var x=this,w=x.f
return new A.aVu(x.b,x.c,x.d,x.e,new A.lqK(x.a,w),null,w.l("aVu<0>"))},
$S(){return this.f.l("aVu<0>(c)")}}
A.lqK.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lqU.prototype={
$1(d){var x=null
return B.a([E.Az(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lqL(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lqL.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lx4.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.cZ("maya"),t=B.d(v.a.c.cZ("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uU(new A.aTm(u,x),x,!1,d,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lx6.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=this.b,p=B.b6(AY.ra,x,x,q,x,x,x,x,x,x,x,x,x,x)
q=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,B.dk(x,x,q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x),x,x,x,x,x)
return B.J(x,!0,x,E.uU(new A.Hu(p,x),A.oBV(t),!1,d,x,q,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:233}
A.lx7.prototype={
$1(d){var x=this.a
new A.luO(x,d).$0()
x.W()
return null},
$S:z+29}
A.luO.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lx8.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vr(d)},
$S:4}
A.lx9.prototype={
$1(d){var x=this.a
new A.luM(x,d).$0()
x.W()
return null},
$S:8}
A.luM.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lxa.prototype={
$1(d){return d.c},
$S:z+30}
A.lxb.prototype={
$1(d){var x=this.a
new A.luL(x,d).$0()
x.W()
return null},
$S:z+31}
A.luL.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lxc.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:315}
A.lxd.prototype={
$1(d){var x=this.a
new A.luK(x,d).$0()
x.W()
return null},
$S:3}
A.luK.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lxe.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:z+32}
A.lxf.prototype={
$1(d){var x=this.a
new A.luJ(x,d).$0()
x.W()
return null},
$S:8}
A.luJ.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lxo.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,new E.b0R(B.a([w?"Cmd":"Ctrl",d],y.s),x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:171}
A.lvc.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"))},
$S:z+0}
A.lvd.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"))},
$S:z+0}
A.lve.prototype={
$1(d){var x=null
return E.uU(I.fq6,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,8,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.lvf.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.D(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:50}
A.jGR.prototype={
$1(d){var x=this.a
x.n(new A.jGI(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jGI.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iNL.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc3(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qN(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nw8($.dp(),p.v(0,"start"),m,u,o,l,q.gpE(),n),E.bzR(B.a([new A.bYp(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,!1,new A.iNn(t),u)],k),u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(new E.Ia(u,x,u,u,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.a)
for(m=y.W,w=0;w<3;++w){v=H.bh[w]
n.push(new E.BK(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),m))}k.push(E.f0A(n,o,new A.iNo(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.NG(!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,s,u,5,2,!1,new A.iNp(t),u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:88}
A.iNn.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMT(x,d).$0()
w.W()
return null},
$S:2}
A.iMT.prototype={
$0(){return this.a.gc3().c=this.b},
$S:0}
A.iNo.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMS(x,d).$0()
w.W()
return null},
$S:1}
A.iMS.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.iNp.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iMR(x,d).$0()
w.W()
return null},
$S:1}
A.iMR.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.lOJ.prototype={
$0(){return new G.a5(new A.lNG(this.a),null)},
$S:z+8}
A.lNG.prototype={
$2(a5,a6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3=null,a4=B.S(a5,C.z)
a4=a4==null?a3:a4.gR()
x=(a4==null?C.x:a4).a_(1)
w=a6.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c ":" \xb7 "
a4=this.a
t=a4.a.c.gnR()
s=new D.e(a4.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=A.elC(a4,1)
q=y.Y
p=B.a([],q)
if(t.length===0)p.push(new A.lMY(a4))
for(o=t.length,n=0;n<t.length;t.length===o||(0,B.H)(t),++n)p.push(new A.lMZ(a4,t[n]))
p.push(new A.lN_(a4,t))
m=new A.VT(s,r,p,AM.il)
l=a4.a.c.go2()
s=new D.e(a4.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=A.elC(a4,v?3:2)
p=B.a([],q)
if(l.length===0)p.push(new A.lN0(a4))
for(o=G.a_(l,0,y._),k=J.P(o.a),o=o.b,j=new G.a0(k,o);j.B();){i={}
h=j.c
h=h>=0?new B.v(o+h,k.gF()):B.M(B.Y())
i.a=i.b=null
i.b=h.a
i.a=h.b
p.push(new A.lN2(i,a4))}p.push(new A.lN3(a4))
g=new A.VT(s,r,p,A3.ny)
f=a4.a.c.gmO()
s=new D.e(a4.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=A.elC(a4,v?4:5)
p=B.a([],q)
if(f.length===0)p.push(new A.lN4(a4))
for(o=f.length,n=0;n<f.length;f.length===o||(0,B.H)(f),++n)p.push(new A.lN5(f[n],a4))
e=new A.VT(s,r,p,A3.nA)
s=new D.e(a4.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=A.elC(a4,v?2:3)
q=B.a([],q)
for(n=0;n<5;++n)q.push(new A.lN6(H.bS[n],a4))
d=new A.VT(s,r,q,A3.ma)
s=a4.a.c.jv(H.iS)
a0=O.ll(new A.lN7(a4,v,u),a4.a.c.a.e.$0(),s,y.k)
s=new A.lO5()
a1=new G.cp(A.oEn(a4),a4.w)
a2=new G.cp(A.oEJ(a4),a4.y)
r=a4.a.c.b.b
q=$.dp()
p=new D.e(r).gcs()[B.b5(q)-1]
o=r===H.ao?"\u060c ":" \xb7 "
q=new D.e(r).hK(q)
r=a4.c
r.toString
r=E.ds(r)
if(r==null)r=$.dq()
k=a4.c
k.toString
k=E.ds(k)
if(k==null)k=$.dq()
k=B.d((p+o+q).toUpperCase(),a3,a3,a3,a3,a3,a3,a3,a3,a3,r.b.at.u(k.a.x),a3,a3,a3,a3,a3)
r=new D.e(a4.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a4.c
q.toString
q=E.ds(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a3,a3,a3,B.d(r,a3,a3,a3,a3,a3,a3,a3,a3,a3,(q==null?$.dq():q).b.c,a3,a3,a3,a3,a3),!1,a3,a3,a3,a3,a3,!1,a3,!1,a3,a3,!0,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,a3,C.o,a3)],p),C.v,a3,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([Y.lT(a3,B.a([new Y.fu(a3,a3,B.a([a1,C.an,a2],p))],y.T),A2.nZ,T.dC,T.fE),A.oDC(a4,m,d,t.length!==0),F.D(B.a([F.R(s.$1(B.a([g,e],p)),1),F.R(a0,1)],p),C.v,a3,C.b,C.j,24,a3,a3)],p))
else C.d.D(q,B.a([a1,a2,B.iy(m,a4.x,a3,a3),g,d,a0,e],p))
return s.$1(q)},
$S:10}
A.lMY.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lMZ.prototype={
$1(d){return A.oDQ(this.a,this.b,d)},
$S:58}
A.lN_.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).o1(new B.aV(t,new A.lLI(),B.aN(t).l("aV<1>")).gag(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uU(I.fqe,new A.lLJ(w),!1,d,v,u,x)},
$S:z+0}
A.lLI.prototype={
$1(d){return d.y},
$S:z+3}
A.lLJ.prototype={
$0(){return this.a.bw(H.d7)},
$S:0}
A.lN0.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lN2.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.uU(new A.Hu(new A.bmu(w,t),new G.ay("today-blocks-lead-"+r,y.O)),t,!1,d,B.d(new D.e(v).nQ(q)+A.niU(s)+s.a.c.c7(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:58}
A.lN3.prototype={
$1(d){var x=null,w=this.a
return E.uU(I.fqp,new A.lLH(w),!1,d,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+0}
A.lLH.prototype={
$0(){return this.a.bw(H.fb)},
$S:0}
A.lN4.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lN5.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.uU(new A.Hu(Ag.Cb,new G.ay("today-later-lead-"+w.a,y.O)),new A.lLF(v,w),!1,d,B.d(new D.e(u).gcs()[B.b5(w.f)-1]+A.niU(v)+v.a.c.c7(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+0}
A.lLF.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lN6.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.uU(new A.aTm(x,new G.ay("today-team-lead-"+t,y.O)),v,!1,d,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+0}
A.lN7.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=A.elC(r,this.b?5:4),o=B.a([],y.Y)
if(J.fh(r.a.c.z.a[0]))o.push(new A.lLD(r))
for(x=G.a_(r.a.c.z.a[0],0,y.m),w=J.P(x.a),x=x.b,v=new G.a0(w,x),u=this.c;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Y())
t.a=t.b=null
t.b=s.a
t.a=s.b
o.push(new A.lLE(t,r,u,e))}return new A.VT(q,p,o,B8.pM)},
$S:z+33}
A.lLD.prototype={
$1(d){var x=null
return E.uU(x,x,!1,d,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:58}
A.lLE.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=U.cW
break
case 1:x=AI.lI
break
case 2:x=Ah.zg
break
case 3:x=Ab.kD
break
default:x=t}x=B.b6(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).l5(q,v.cZ(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oW(s,q)
return E.uU(new A.Hu(x,new G.ay("today-feed-lead-"+r,y.O)),t,!1,d,B.d(v+u.c+B.jG(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+0}
A.lO5.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lFP.prototype={
$3$level(d,e,f){var x=f?T.fE:T.m7
return Y.lT(null,B.a([new Y.fu(null,null,B.a([d,C.an,e],y.p))],y.T),A2.nZ,T.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:175}
A.lHQ.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+3}
A.lIg.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.aXE(null,new A.lIS(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o3(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lIS.prototype={
$1(d){var x,w,v,u,t,s,r,q=this,p=null,o=q.a,n=B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),m=q.b,l=B.a([E.RF(B.d(new D.e(m.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,new A.lIq(d))],y.p),k=new D.e(m.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen"),j=q.c,i=C.i.G(j,1,1.6)
j=j>1.4?3:5
x=B.a([],y.c)
for(w=q.d,v=w.length,u=y.s,t=0;t<w.length;w.length===v||(0,B.H)(w),++t){s=w[t]
r=m.a.c
x.push(new S.bV(D.aW(s.b,r.b.b),p,p,p,p,B.a([r.c7(s.d)],u),p,!0,s.a))}return E.b0N(l,B.J(p,p,p,E.nw4(!0,x,k,52*i*j,new A.lIr(d),p),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p),!1,p,n)},
$S:z+2}
A.lIq.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lIr.prototype={
$1(d){var x=B.fS(d.x)
B.aB(this.a,!1).aR(x)
return null},
$S:z+34}
A.lHh.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new D.e(t).of(s)
u=new D.e(u.a.c.b.b).oO(x)
t=w.e
t=w.d?t.w:t.x
return new B.he(B.J(v,v,v,AC.cK(C.F,B.d(x,K.ji,v,v,v,v,v,v,v,v,w.c.f.v9(t,A4.a6,44,1.1),v,C.U,v,v,v),As.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lHR.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lHS.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Az(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Aj.G4,!1,A8.hI,s.gou())
s=u.b.length===0
x=s?t:u.c
w=E.k5(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.G0,!1,A8.i1,x,t)
if(u.d)v=A7.tr(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Az(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.G_,!1,t,s)}s=e.d<1/0?C.a9:C.R
return B.h(B.a([new F.at(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lKA.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.x:o).a_(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dL(v.gj7().length)
t=new D.e(o.a.c.b.b).aY(this.b)
v=o.a.c.b.b
s=new A.ci2(AN.lH,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lKq(o),Ad.w6)
r=new A.ci2(Ab.kD,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lKr(o),Ad.w7)
q=new A.ds_(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new Az.eb(F.D(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lKq.prototype={
$0(){return this.a.bw(H.d7)},
$S:0}
A.lKr.prototype={
$0(){return this.a.bw(H.fb)},
$S:0}
A.lGb.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.jNG.prototype={
$1(d){return d.a===this.a.c},
$S:94}
A.iyF.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ixV.prototype={
$2(d,e){var x,w=null,v=this.b,u=A0.e4(v.f,-1,C.O,1),t=this.a,s=t.c
if(s<=0)t=B6.oe
else{x=e.d
x=C.i.G(x*s,14,x)
t=t.d?w:A0.e4(v.ax,-1,C.O,1.5)
t=new B.u(14,x,new B.ad(new B.ai(this.c,w,t,w,w,w,w,C.V),C.S,w,w),w)}return new B.ad(new B.ai(v.e,w,u,w,w,w,w,C.V),C.S,new B.a7(Ao.be,w,w,t,w),w)},
$S:257}
A.m0x.prototype={
$1(d){return new E.a3w(d,null)},
$S:z+36}
A.m0e.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.b0N(B.a([E.RF(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.m_N(d)),E.k5(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.m_O(d),x),E.Az(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.m_Q(d))],y.p),u,!1,x,v)},
$S:z+2}
A.m_N.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m_O.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.m_Q.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.m1c.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.lZQ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.aos(E.na7(E.Az(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lZo(h)),R.cjo,k,x),k,1040,!0,k)}g=B.a([],y.f)
for(x=G.a_(B.a([new B.v(h.w,L.aG),new B.v(h.x,L.bq),new B.v(h.y,L.bq),new B.v(h.z,L.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a3x(s.a,new D.e(u).gkh()[t].a,new D.e(u).gkh()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.J)
for(r=0;r<4;++r){u=H.bJ[r].a
q=Ai.rq[u]
p=new D.e(h.a.c.b.b)
v.push(new E.aon(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),new B.N([p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.cZ(j)
n=h.a.c.cZ(j)
m=B.d(h.a.c.cZ(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.uU(new A.aTm(n,k),new A.lZp(h),!1,!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.oF1(h)
break
case 1:o=A.oBe(h)
break
case 2:o=A.oCo(h)
break
case 3:o=A.oCa(h)
break
default:o=k}return E.nwq(E.f0r(new G.a5(new A.lZq(h),k),o,v,I.fsO,E.o43(),new A.lZr(h),q.a,p==null,u),x.gpH(),w,g)},
$S:12}
A.lZo.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(H.bj)
return null},
$S:0}
A.lZr.prototype={
$1(d){return this.a.bw(H.bJ[d])},
$S:2}
A.lZq.prototype={
$2(d,e){var x,w=null,v="Add entry",u="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",t="\u8a18\u9332\u3092\u8ffd\u52a0",s="Eintrag hinzuf\xfcgen",r=this.a,q=r.a
if(e.b<120){q=q.c.b.b
x=new D.e(q).j(v,u,t,s)
q=new D.e(q).j(v,u,t,s)
x=E.Yj(E.ta(X.el,w,A.ltC(r),!0,q,w),x)
r=x}else{r=A.ltC(r)
r=E.Az(!1,B.d(new D.e(q.c.b.b).j(v,u,t,s),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),X.el,!1,w,r)}return r},
$S:931}
A.lZp.prototype={
$0(){return this.a.bw(H.o4)},
$S:0}
A.kOI.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kOJ(w),t=new A.kOK(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nw_(q,new A.kOF(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kOG(u),new A.kOH(u),K.ia,s,"Stint")},
$S:z+37}
A.kOJ.prototype={
$1(d){var x=this.a
return new A.cmC(x.gfw(),x.e)},
$S:7}
A.kOK.prototype={
$1(d){var x=this.a,w=E.o5X(x.r,x.f,d)
if(x.c){x=w.b
return E.RJ(w.b1,w.c8,w.Y,w.L,w.dM,w.cL,w.CW,w.at,w.rx,w.y1,w.c4,w.fm,w.k3,w.p1,w.x1,w.a,w.A,null,w.f,w.y2,w.aK,Bf.i_,w.b4,w.a8,w.am,w.U,w.e,w.e2,w.as,w.k2,w.w,w.z,w.ah,w.ch,w.fy,w.dx,w.r,w.db,w.xr,w.x2,w.cw,w.dq,w.fx,w.RG,w.Q,w.cz,w.id,w.go,w.da,w.cG,w.bs,w.ax,w.p4,w.k4,w.R8,w.bo,w.bc,w.bX,w.bP,w.cp,w.aE,w.p2,w.fr,w.x,w.d,w.al,w.eX,w.p3,w.e9,w.cy,w.bg,w.cg,w.fR,w.cA,w.bH,w.ok,w.c_,w.aC,w.k1,w.b8,w.y,w.ay,w.dy,x,w.ry,w.be,w.cC,w.cx,w.bN,w.bm,w.to)}return w},
$S:z+38}
A.kOG.prototype={
$1(d){return B.a([A.nln(this.a)],y.g)},
$S:153}
A.kOH.prototype={
$1(d){return A.nln(this.a)},
$S:103}
A.kOF.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.x}else q=new B.c0(q)
q=r.oJ(!0,q)
r=this.a
x=B.az(y.cl,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kOD(r))}e.toString
return new O.hn(s,B.hx(Be.Dq(new AF.hw(x,e,t),new A.kOE(r)),q),t)},
$S:z+25}
A.kOE.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.i8()},
$S:0}
A.kOD.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.hl()},
$S:0}
A.mdl.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:131};(function installTearOffs(){var x=a._instance_0u
x(A.c0b.prototype,"giv","cf",5)
var w
x(w=A.brC.prototype,"gic","hl",4)
x(w,"gip","ed",5)
x(w,"gkT","i8",4)})();(function inheritance(){var x=a.inheritMany
x(B.i,[A.cDO,A.cCY,A.bqK,A.bYp,A.bjG,A.Hu,A.bmu,A.c5B,A.ci2,A.VT,A.ds_,A.drO,A.eed,A.aTm])
x(B.dR,[A.f0U,A.eZt,A.iiY,A.iiI,A.iii,A.iit,A.iih,A.lfN,A.ljI,A.ljJ,A.ljK,A.ljL,A.ljN,A.lac,A.lad,A.l9P,A.lae,A.l97,A.l8L,A.l98,A.l99,A.lh0,A.lgP,A.lgg,A.lgs,A.lft,A.lbE,A.lbD,A.lbC,A.lbA,A.ldv,A.ldw,A.mc8,A.lyv,A.lsn,A.lsp,A.ltQ,A.lt3,A.ltZ,A.lxJ,A.lxK,A.lr9,A.lqL,A.luO,A.luM,A.luL,A.luK,A.luJ,A.jGI,A.iMT,A.iMS,A.iMR,A.lOJ,A.lLJ,A.lLH,A.lLF,A.lIg,A.lIq,A.lKq,A.lKr,A.lGb,A.m_N,A.m_O,A.m_Q,A.m1c,A.lZo,A.lZp,A.kOE,A.kOD])
x(B.d8,[A.f0T,A.eZs,A.iFI,A.iFJ,A.iKD,A.iHx,A.iHy,A.iHz,A.iGi,A.iGj,A.iHA,A.iHB,A.iHC,A.iHE,A.iHF,A.iHG,A.ij2,A.iiM,A.iiB,A.iiC,A.kgz,A.lmA,A.lmy,A.lml,A.llb,A.lla,A.ll8,A.ll9,A.lhf,A.liF,A.ljH,A.lib,A.lia,A.li8,A.li7,A.l95,A.l96,A.lgr,A.ldT,A.lcn,A.lco,A.lcp,A.lcq,A.ldS,A.ld1,A.mcF,A.mcE,A.mcG,A.mc7,A.lyu,A.lrG,A.lrE,A.lth,A.ltg,A.ly4,A.lrq,A.lqV,A.lqK,A.lqU,A.lx4,A.lx6,A.lx7,A.lx8,A.lx9,A.lxa,A.lxb,A.lxc,A.lxd,A.lxf,A.lxo,A.lvc,A.lvd,A.lve,A.jGR,A.iNn,A.iNo,A.iNp,A.lMY,A.lMZ,A.lN_,A.lLI,A.lN0,A.lN2,A.lN3,A.lN4,A.lN5,A.lN6,A.lLD,A.lLE,A.lO5,A.lFP,A.lHQ,A.lIS,A.lIr,A.lHh,A.jNG,A.m0x,A.m0e,A.lZr,A.kOJ,A.kOK,A.kOG,A.kOH,A.mdl])
x(B.k,[A.c_V,A.aVu,A.aUa,A.bRu,A.cmC])
x(B.m,[A.c0b,A.c9r,A.c0F,A.brC,A.ee6])
x(B.dV,[A.iF8,A.iF9,A.iKL,A.iKo,A.iHI,A.iHH,A.iK5,A.iiQ,A.lm6,A.llC,A.ll7,A.lkr,A.liA,A.ljO,A.laC,A.ldu,A.ld0,A.m4A,A.lyc,A.lso,A.lxe,A.lvf,A.iNL,A.lNG,A.lN7,A.lHR,A.lHS,A.lKA,A.iyF,A.ixV,A.lZQ,A.lZq,A.kOI,A.kOF])})()
B.cz(b.typeUniverse,JSON.parse('{"bqK":{"i":[],"b":[]},"cDO":{"i":[],"b":[]},"cCY":{"i":[],"b":[]},"c_V":{"k":[],"b":[]},"bjG":{"i":[],"b":[]},"aVu":{"k":[],"b":[]},"aUa":{"k":[],"b":[]},"c0F":{"m":["aUa"]},"VT":{"i":[],"b":[]},"brC":{"m":["cmC"]},"bRu":{"k":[],"b":[]},"cmC":{"k":[],"b":[]},"c0b":{"m":["c_V"]},"bYp":{"i":[],"b":[]},"c9r":{"m":["aVu<1>"]},"Hu":{"i":[],"b":[]},"bmu":{"i":[],"b":[]},"c5B":{"i":[],"b":[]},"ci2":{"i":[],"b":[]},"ds_":{"i":[],"b":[]},"drO":{"i":[],"b":[]},"eed":{"i":[],"b":[]},"aTm":{"i":[],"b":[]},"ee6":{"m":["bRu"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eT"),u:x("b0L"),q:x("NE<en>"),W:x("BK<l>"),D:x("BK<ek>"),n:x("BK<el>"),k:x("aX"),I:x("e3"),Z:x("o<f>"),J:x("o<aon>"),o:x("o<a3t>"),K:x("o<NE<en>>"),a:x("o<BK<l>>"),x:x("o<BK<ek>>"),d:x("o<BK<el>>"),V:x("o<RI>"),f:x("o<a3x>"),R:x("o<fM>"),e:x("o<cG>"),E:x("o<dd>"),c:x("o<bV>"),C:x("o<ej>"),U:x("o<+(dO<m<k>>,jv)>"),g:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),L:x("o<bg?>"),Y:x("o<b(A)>"),r:x("al<fk>"),z:x("al<m<k>>"),F:x("al<c0F>"),t:x("al<brC>"),w:x("eU"),j:x("en"),G:x("ew"),b:x("+(dO<m<k>>,jv)"),P:x("+id,name(l,+(l,l,l,l))"),m:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),cl:x("h_"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),v:x("lD<l>"),O:x("ay<l>"),l:x("b"),h:x("b(A)"),y:x("A"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.bak=new Z.pF(C.B2,C.p)
I.cji=new E.aot(null,56,null)
I.fq0=new A.c5B(!0,10,AJ.kR)
I.fq6=new A.Hu(Au.xb,null)
I.fqe=new A.Hu(Ae.v8,AO.oT)
I.fqp=new A.Hu(Af.rb,null)
I.fsO=new A.eed(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pg1","obm",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.nrg(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["ClHYftWociHSRENCCVWt/EEDQYI="]=a.current})($__dart_deferred_initializers__);