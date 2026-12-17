((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ae,Af,Ag,Ah,Ai,Aj,Z,Ak,H,Al,V,A4,Am,W,An,Ao,Ap,Aq,Ar,A5,As,At,S,Au,Av,Aw,T,Ax,A={
nO0(d){var x,w,v,u,t=null,s=Q.we(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).aX(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aX(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.dS
break A}u=N.eR
break A}s=A.fva(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,t,u,s)
x=d.a.c.b.b
v=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aX(p)
return B.a([s,A.fva(t,t,new D.e(d.a.c.b.b).pZ(o),v,t,t,x)],y.o)},
owp(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpz(),t)
x=A.fva(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,u,x)
break A}return x},
nNf(d,e,f){var x=null
return new A.dx0(B.a([E.bFA(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.fss(new B.a7(C.aU,x,x,f,x),x)],y.p),x)},
nNW(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wc(d.a.c),t=d.a.c,s=t.b.b
return A.nNf(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.bFo(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).glb(),Q.wd(t),null))},
nNm(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Estimate and actual time",k="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",j="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",i="Gesch\xe4tzte und tats\xe4chliche Zeit",h=new D.e(a1.a.c.b.b).j(l,k,j,i),g=y.p,f=B.a([],g),e=a1.a.c.glk().length,d=a1.a,a0=a1.c
if(e===0){g=new D.e(d.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
a0.toString
a0=E.da(a0)
f.push(B.d(g,m,m,m,m,m,m,m,m,m,(a0==null?$.d4():a0).b.w,m,m,m,m,m))}else{e=new D.e(d.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
a0.toString
a0=E.da(a0)
e=B.d(e,m,m,m,m,m,m,m,m,m,(a0==null?$.d4():a0).b.w,m,m,m,m,m)
d=new D.e(a1.a.c.b.b).j(l,k,j,i)
a0=B.a([],y.q)
for(x=Q.wa(a1.a.c),w=x.length,v=y.f,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=B.a([],v)
for(r=t.b,q=r.length,p=0;p<r.length;r.length===q||(0,B.H)(r),++p){o=r[p]
n=o.b
if(n!=null)s.push(new B.v(o.a/60,n/60))}a0.push(new E.au2(t.a,s))}x=a1.a.c
w=new D.e(x.b.b).gn4()
C.d.D(f,B.a([e,E.nzK(new A.kfp(a1),a2,d,Q.wb(x),a0,w)],g))}return A.nNf(a1,h,B.h(f,C.k,m,C.b,C.j,12,C.c))},
ozZ(d){var x=null
return AT.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.llm(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lln(d),y.H)},
ozo(d){return new A.leF(d)},
nPD(d){var x
d.e.fK(M.ds)
x=d.a.c
new A.lg7().$1(x.c)
x.W()},
nPN(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.c,m=o.gjo(),l=J.hg(d.a.c.z.a[3])&&n.gne()
o=d.a.c
x=o.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b4t(B.a([E.YW(E.AE(B.b6(AQ.qa,p,p,p,p,p,p,p,p,p,p,p,p,p),o.gdU(),!1,p,x),x),d.giC()],v),p,w)
t=new A.lht()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(p,p,p,E.nzM(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),p,new A.lih(d)),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,x,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
w=A.oz7(d)
o=n.gj_()
s=d.a
if(o===0)o=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{o=s.c.b.b
o=new D.e(o).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(o).dI(n.gj_())+")"}w=E.kP(B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),W.G0,!1,p,w)
o=d.a.c
s=o.e
r=B.b6(s?V.es:Ao.tw,p,p,p,p,p,p,p,p,p,p,p,p,p)
o=o.b.b
o=B.a([x,A8.tq(w,p,p,8,E.kP(B.d(s?new D.e(o).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(o).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r,!1,p,new A.lii(d)),8)],v)
if(n.gj_()>0){x=B.a([],v)
w=n.a
if(w!==L.fl)x.push(t.$2(new D.e(d.a.c.b.b).tk(w),new A.lij(d)))
for(w=n.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c4(s),new A.lil(d,s)))}for(w=n.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cW(s),new A.lim(d,s)))}o.push(Aa.i3(x,M.av,8,8))}if(d.a.c.e)o.push(A.oyg(d))
x=d.a
if(l){x=x.c.b.b
w=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=A.ozo(d)
q=E.a4v(B.a([E.kP(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,r)],v),Az.aCu,s,w,p)}else{x=x.c.b.b
w=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.a4v(C.aC,I.dCX,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),w,K.tu)}x=d.a.c
if(x.y!==L.eq){o=B.aL(o,y.l)
o.push(d.jS(new A.lin(q)))
return E.nbw(new A.HA(B.h(o,C.k,p,C.b,C.j,16,C.c),u,p,!0,1136,p),x.gdU())}o=B.aL(o,y.l)
w=m.length
if(w===0)o.push(q)
else o.push(E.bFA(B.d(new D.e(d.a.c.b.b).oj(w),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!0))
return E.nbw(new A.HA(B_.t8(0,p,C.m,p,C.u,p,M.h5,p,p,p,!1,p,C.x,!1,B.a([new Ad.oc(B.h(o,C.k,p,C.b,C.j,16,C.c),p),Ba.Jh(new A.lio(m,d),m.length,p),I.eXk],v)),u,p,!1,1136,p),x.gdU())},
oyg(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nP6(d,S.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.cKp(p,B.d(new D.e(m.b.b).on(S.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,K.a9a),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(M.L,B.a([m,E.St(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x.gom())],w),M.ax,C.y,M.L,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new S.lE(q,u).gaf(0)===0?p:s.d
v.push(new E.Ik(K.b5n,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),s.c,s.x,!1,p))}return B.h(B.a([x,E.nzW(v,new A.l8u(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
oyv(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=S.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Ho(E.nbp(q,q,C.n,x),q):new A.aT7(o.cW(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hI(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=d.a.c
u=m.e
t=u?q:Ay.afZ
s=E.xD(new B.a6(!0,o,q),new A.l90(d,e),x,v,w,t)
if(u)s=new B.cU(B.J(q,q,x,s,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=m.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
o=B.a([new Ab.ej(m,q,new A.l91(d,n,e),!1,q),new Ab.ej(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.l92(d,n),!0,q)],y.C)
r=E.nzP(d.a.c.e?s:new B.ac(C.aK,q,C.a0,C.m,B.a([s,new B.n(Aj.yY,A.oyE(d,n,p),q)],y.p),q),o)
if(!f)return r
return B.h(B.a([r,I.aAI],y.p),C.k,q,C.b,C.j,0,C.c)},
nP6(d,e){var x,w,v,u,t=null,s=e.gf9(e)&&J.n8(d.a.c.z.a[3],new A.l7P(e)).cK(0,new A.l7Q()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b6(s?An.L2:V.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new Y.cV(x,t,u,new A.l7R(d,e,s),t,t,t,t,!1,!1),new Y.cV(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,I.dDu,new A.l7S(d,e),t,t,t,t,!1,!1),new Y.cV(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,Au.TG,new A.l7T(d,e),t,t,t,t,!0,!1)],y.r)},
oyE(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===G.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.ftG(new A.l9H(t+s+f),A.nP6(d,e),u)},
bpO(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpO=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bpO)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpO,w)},
nPr(d,e){return A.bpO(d,e,new A.lfT(d,e))},
ej3(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ej3=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.maQ(null,new A.lfh(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ej3)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpO(d,e,new A.lfi(d,e,u)),$async$ej3)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ej3,w)},
lad(d){return A.oyR(d)},
oyR(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lad=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.maQ(new A.lcI(u,d),new A.lcJ(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lad)
case 2:return B.ap(null,w)}})
return B.aq($async$lad,w)},
oz7(d){return new A.lek(d)},
oFI(d){return new H.a5(new A.m3q(d),null)},
maQ(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mbr(x,i))
if(v==null)v=C.aC
return E.o4o(new A.mbs(e),g,v,w,i)}return E.ex1(new A.mbt(d,h,e,f,i),g,!1,i)},
nSa(d,e,f,g,h){var x,w,v,u=null,t=B.a([],y.p)
for(x=g.length,w=0;w<g.length;g.length===x||(0,B.H)(g),++w){v=g[w]
t.push(new E.b4v(h.k(0,v),new A.m3Q(f,h,v),new B.N(d.$1(v),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,u))}return E.nzn(t,u,u,e)},
oAW(d){var x,w,v,u,t,s,r,q=null,p="Zeiterfassung",o=d.a.c,n=o.w
o=new D.e(o.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p)
x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?q:x.gS()
x=(x==null?C.w:x).Z(1)
w=y.p
v=B.a([],w)
for(u=0;u<2;++u){t=A7.eL[u]
s=new D.e(d.a.c.b.b)
v.push(new B.N([s.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),s.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][t.a],q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q))}r=E.nby(x>1.4,new A.lxA(d),n.a,o,v)
o=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
o=E.b4t(B.a([d.giC()],w),q,o)
return new A.HA(d.jS(new A.lxB(r,d,n)),o,q,!0,1136,q)},
nQ4(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qg(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.YW(E.AE(B.b6(AU.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lr7(d),!1,v,x),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new H.a5(new A.lr8(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.YW(E.AE(B.b6(AV.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lr9(d),!1,v,u),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oAj(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.da(a5)
if(a5==null)a5=$.d4()
x=a6.c
x.toString
x=E.da(x)
w=(x==null?$.d4():x).a
x=a6.a.c
v=x.Q
u=x.ml(v)
if(u.length===0)return E.a4v(C.aC,At.tx,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4)
x=a6.a.c.pt(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nj(v),q=r.length,a5=a5.b.f,p=w.r,o=y.R,n=w.w,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).ni(l)
j=a6.a.c
i=j.b.b
h=i===G.ao?"\u060c ":" \xb7 "
j=new D.e(i).aX(j.hq(v)[B.b5(l)-1])
j=B.a([new B.bP(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaO(u),g=new B.mb(h,new A.lqs(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).fO(f[5])
a1=new D.e(a6.a.c.b.b).fO(f[1])
a2=a6.a.c
a3=a2.b.b===G.ao?"\u060c ":" \xb7 "
i.push(new E.YS(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.c4(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.Ho(new A.bmd(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aX(f[1]-f[5]),a4,a5.cC(p,Z.a5),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,a4))}s.push(E.nzu(B.h(i,C.k,a4,C.b,C.j,0,C.c),new B.N(a4,new B.bP(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),l))}return E.nzi(s,x,B6.dF,!0,new A.lqt(a6,v),y.k)},
oB5(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kz(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.an(e),B.av(e),B.aF(e)+x,0,0,0,0)
w=d.a.c.hq(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.P(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcr()[B.b5(r.b)-1]+" "+new D.e(q).aX(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
i=(i==null?C.w:i).Z(12)
t=d.a.c.b.b
s=new D.e(t).j(m,l,k,j)
t=C.d.aC(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===G.ao?G.cd[B.b5(o)-1]:new D.e(u).gcr()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(m,l,k,j)
r=B.a([],y.c)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.a4p(u,r)],y.P)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a6(!0,E.nzk(180*C.i.G(i/12,1,1.6),v,r,u),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
lrK(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lrK=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.E)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.maQ(new A.ls5(u,d),new A.ls6(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lrK)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n1x(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lrK,w)},
lsv(d){return new A.lsH(d)},
oAt(d){return new A.lsR(d)},
lwq(d){var x=0,w=B.ar(y.H),v
var $async$lwq=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.ex1(new A.lwX(d),v,!0,y.y),$async$lwq)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fe(G.bj)}return B.ap(null,w)}})
return B.aq($async$lwq,w)},
nhv(d,e,f,g,h,i,j){var x=null,w=f.$1(i),v=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=f.$1(i),t=d.c
t.toString
t=E.da(t)
return B.J(x,!0,x,E.xD(x,new A.lqj(i,d,e,h,f,g,j),!1,x,v,B.d(u,x,x,x,x,x,x,x,x,x,(t==null?$.d4():t).b.w,x,x,x,x,x)),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,w)},
oAI(a0){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Fieldwork Studio",k="Sign out",j="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",i="Abmelden",h="Weekly target",g="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",f="Wochenziel",e=a0.a.c.b,d=a0.c
d.toString
d=E.da(d)
x=(d==null?$.d4():d).a.at
d=a0.a.c
w=new D.e(d.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
d=d.cW("maya")
v=B.d(a0.a.c.cW("maya"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=a0.a.c.b.b
v=E.xD(new A.aT7(d,m),m,!1,B.d(new D.e(u).j(l,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",l),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v,m)
d=new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i)
t=B.b6(AX.ra,m,m,x,m,m,m,m,m,m,m,m,m,m)
u=B.d(new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i),m,m,m,m,m,m,m,m,m,B.dl(m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m),m,m,m,m,m)
s=y.p
r=E.b4z(B.a([v,B.J(m,!0,m,E.xD(new A.Ho(t,m),A.oAt(a0),!1,m,u,m),!1,m,m,m,m,m,!0,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)],s),B.d(w,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
w=a0.a.c.b.b
d=new D.e(w).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
w=A.nhv(a0,new D.e(w).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(w).gD5(),new A.lvA(e),L.iw,e.a,y.h)
u=new D.e(a0.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=e.d
v=t==null?0:t
q=E.b4z(B.a([w,A.nhv(a0,u,new A.lvB(a0),new A.lvC(e),Bb.xo,v,y.cb),A.nhv(a0,new D.e(a0.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lvD(),new A.lvF(e),G.i8,e.b,y.G)],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=B.d(new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=e.e
p=E.b4z(B.a([new A.aUY(B.Q(E.nzt(new A.lvG(a0),60,5,new A.lvH(e),new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),1,u/60),m,m),m)],s),v)
v=new A.lwh(a0,P.et())
u=a0.a.c.b.b
d=new D.e(u).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
o=E.b4z(B.a([E.xD(m,m,!1,m,B.d(new D.e(u).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.f8)),E.xD(m,m,!1,m,B.d(new D.e(a0.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.cT))],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=new D.e(d).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
n=E.b4z(B.a([E.xD(I.foB,m,!1,m,B.d(new D.e(d).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),m,m,8,m,m,m,m,m,m,m,m,m,m,m,m),m)],s),B.d(v,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
v=B.d(new D.e(a0.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
return new A.HA(new H.a5(new A.lvI(r,p,n,q,o,a0),m),E.b4t(B.a([a0.giC()],s),m,v),m,!0,1136,m)},
nhG(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
oDy(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b4t(B.a([E.YW(E.AE(B.b6(AM.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gip(),!1,x,w),w),new H.co(d.giC(),d.z)],y.p),x,v)
return new A.HA(d.jS(new A.lNz(d)),v,x,!0,1136,x)},
oCb(d,e,f,g){var x=null,w=new A.lEI()
return B.h(B.a([w.$2(E.bFA(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.bFA(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1)),w.$3$level(B.iy(e.xl(),d.x,x,x),f.xl(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oCW(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lGD(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.da(w)
t=(w==null?$.d4():w).a
w=d.c
w.toString
w=E.da(w)
s=(w==null?$.d4():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.w:w).Z(1)
w=new A.lG9(d,j,s,x,t)
v=d.c
v.toString
v=B.S(v,C.z)
v=v==null?l:v.gS()
if(v==null)v=C.w
p=s.x
o=p.r
o.toString
o=v.Z(o)
v=C.i.G(q,1,1.35)
n=d.a
n=x?new D.e(n.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=y.p
p=F.C(B.a([new A.dHN(o*0.3,new A.c5_(x,10*v,AH.ny),l),new F.au(1,C.R,B.d(n,AI.m7,l,l,l,l,l,l,l,l,p.u(x?t.r:t.w),l,l,l,l,l),l)],m),C.di,l,C.b,C.j,8,C.aN,l)
v=d.a
if(x){v=v.c.b.b
v=D.aW(i.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
o=x?t.r:t.w
o=B.a([p,B.d(v,L.jg,l,l,l,l,l,l,l,l,s.e.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.c4(i.d)+A.nhG(d)+new D.e(d.a.c.b.b).oo(j.a),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===G.lc&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).l5(r,v.cW(r.a[3])),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jw(C.eI)
k=O.lm(new A.lGE(w),d.a.c.a.e.$0(),k,y.k)}return new H.a5(new A.lGF(d,u,new A.lH8(x,d,q,u),x,E.fss(B.h(B.a([v,k],m),C.k,l,C.cU,C.j,8,C.c),AF.lb)),L.iL)},
oDh(d){var x=$.dn(),w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
return new H.a5(new A.lJs(d,d.a.c.jc(w),d.a.c.hq(w)),null)},
oCA(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.z.a[4]
o=o==null?q:o.b
x=e.a
w=p.c4(e.d)
v=D.aW(e.b,d.a.c.b.b)
p=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.da(t)
t=B.dl(q,q,(t==null?$.d4():t).a.w,q,C.ki,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else t=q
t=B.d(v,q,q,q,q,q,q,q,q,q,t,q,q,q,q,q)
s=B.d(w,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
r=E.nbp(q,q,C.n,u)
o=o===x?B.J(q,q,q,I.fov,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q):q
return new B.cU(B.J(q,q,u,E.xD(new B.a6(!0,new A.Ho(r,new H.ax("today-plan-lead-"+x,p)),q),new A.lF2(d,e),!1,s,t,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),new H.ax("plan-"+x,p))},
oJE(d){var x,w=C.A.lu(C.A.c7(d),B.f_("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mi(new B.nW(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mi(new B.nW(C.d.gb5(w)).gai(0))},
mYG(d){var x=0,w=B.ar(y.l),v
var $async$mYG=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o2m(),$async$mYG)
case 3:v=new A.bRb(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYG,w)},
c_g:function c_g(d,e,f){this.c=d
this.d=e
this.a=f},
c_N:function c_N(){var _=this
_.e=_.d=$
_.c=_.a=null},
iE7:function iE7(d){this.a=d},
iE9:function iE9(d){this.a=d},
iEJ:function iEJ(d){this.a=d},
iEK:function iEK(d){this.a=d},
iK5:function iK5(d,e){this.a=d
this.b=e},
iJs:function iJs(d,e,f){this.a=d
this.b=e
this.c=f},
iG0:function iG0(d){this.a=d},
iFQ:function iFQ(d){this.a=d},
iFR:function iFR(d,e){this.a=d
this.b=e},
iFS:function iFS(d,e){this.a=d
this.b=e},
iG_:function iG_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iFj:function iFj(d,e){this.a=d
this.b=e},
iFk:function iFk(d,e){this.a=d
this.b=e},
iFU:function iFU(d,e){this.a=d
this.b=e},
iFV:function iFV(d,e){this.a=d
this.b=e},
iFW:function iFW(d,e){this.a=d
this.b=e},
iFX:function iFX(d,e){this.a=d
this.b=e},
iFY:function iFY(d,e){this.a=d
this.b=e},
iFZ:function iFZ(d){this.a=d},
aUY:function aUY(d,e){this.c=d
this.a=e},
dlR:function dlR(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
ih6:function ih6(d){this.a=d},
kfp:function kfp(d){this.a=d},
dx0:function dx0(d,e){this.c=d
this.a=e},
V0:function V0(d,e,f){this.dH$=d
this.ae$=e
this.a=f},
cc3:function cc3(d,e,f,g,h){var _=this
_.cA$=d
_.a3$=e
_.bA$=f
_.dy=g
_.b=_.fy=null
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
_.dx=$},
k91:function k91(d){this.a=d},
k96:function k96(d){this.a=d},
k94:function k94(d){this.a=d},
k95:function k95(d){this.a=d},
k93:function k93(d){this.a=d},
k92:function k92(d){this.a=d},
lln:function lln(d){this.a=d},
llm:function llm(d){this.a=d},
llc:function llc(d){this.a=d},
lkY:function lkY(d){this.a=d},
lkJ:function lkJ(d){this.a=d},
ljV:function ljV(d){this.a=d},
ljU:function ljU(d,e){this.a=d
this.b=e},
ljS:function ljS(){},
ljR:function ljR(d,e){this.a=d
this.b=e},
ljj:function ljj(d,e){this.a=d
this.b=e},
ljT:function ljT(d){this.a=d},
leF:function leF(d){this.a=d},
lg7:function lg7(){},
lht:function lht(){},
lhy:function lhy(d){this.a=d},
lih:function lih(d){this.a=d},
lgQ:function lgQ(d){this.a=d},
lii:function lii(d){this.a=d},
lij:function lij(d){this.a=d},
lgP:function lgP(){},
lil:function lil(d,e){this.a=d
this.b=e},
lgO:function lgO(d){this.a=d},
lim:function lim(d,e){this.a=d
this.b=e},
lgN:function lgN(d){this.a=d},
lin:function lin(d){this.a=d},
lio:function lio(d,e){this.a=d
this.b=e},
l8u:function l8u(d,e){this.a=d
this.b=e},
l8q:function l8q(d){this.a=d},
l90:function l90(d,e){this.a=d
this.b=e},
l91:function l91(d,e,f){this.a=d
this.b=e
this.c=f},
l8H:function l8H(d,e,f){this.a=d
this.b=e
this.c=f},
l92:function l92(d,e){this.a=d
this.b=e},
l7P:function l7P(d){this.a=d},
l7Q:function l7Q(){},
l7R:function l7R(d,e,f){this.a=d
this.b=e
this.c=f},
l7D:function l7D(d,e,f){this.a=d
this.b=e
this.c=f},
l7S:function l7S(d,e){this.a=d
this.b=e},
l7T:function l7T(d,e){this.a=d
this.b=e},
l9H:function l9H(d){this.a=d},
lfT:function lfT(d,e){this.a=d
this.b=e},
lfH:function lfH(d,e){this.a=d
this.b=e},
lfh:function lfh(d){this.a=d},
lf8:function lf8(d,e){this.a=d
this.b=e},
lfi:function lfi(d,e,f){this.a=d
this.b=e
this.c=f},
lek:function lek(d){this.a=d},
lcJ:function lcJ(d,e){this.a=d
this.b=e},
lch:function lch(d,e){this.a=d
this.b=e},
lbR:function lbR(d,e,f){this.a=d
this.b=e
this.c=f},
lb8:function lb8(d,e){this.a=d
this.b=e},
lap:function lap(d,e){this.a=d
this.b=e},
lb9:function lb9(d,e){this.a=d
this.b=e},
lao:function lao(d,e){this.a=d
this.b=e},
lba:function lba(d,e){this.a=d
this.b=e},
lan:function lan(d,e){this.a=d
this.b=e},
lbc:function lbc(d,e){this.a=d
this.b=e},
lam:function lam(d,e){this.a=d
this.b=e},
lcI:function lcI(d,e){this.a=d
this.b=e},
lci:function lci(d,e){this.a=d
this.b=e},
lcj:function lcj(d,e,f){this.a=d
this.b=e
this.c=f},
lbS:function lbS(d){this.a=d},
m3q:function m3q(d){this.a=d},
mbs:function mbs(d){this.a=d},
mbr:function mbr(d,e){this.a=d
this.b=e},
mbt:function mbt(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
maX:function maX(d,e){this.a=d
this.b=e},
maY:function maY(d){this.a=d},
m3Q:function m3Q(d,e,f){this.a=d
this.b=e
this.c=f},
lxA:function lxA(d){this.a=d},
lxB:function lxB(d,e,f){this.a=d
this.b=e
this.c=f},
lxh:function lxh(d,e,f){this.a=d
this.b=e
this.c=f},
lr7:function lr7(d){this.a=d},
lr8:function lr8(d,e){this.a=d
this.b=e},
lr9:function lr9(d){this.a=d},
lqt:function lqt(d,e){this.a=d
this.b=e},
lqs:function lqs(d){this.a=d},
lsH:function lsH(d){this.a=d},
ls6:function ls6(d,e){this.a=d
this.b=e},
ls5:function ls5(d,e){this.a=d
this.b=e},
lrW:function lrW(d,e){this.a=d
this.b=e},
lsR:function lsR(d){this.a=d},
lwX:function lwX(d){this.a=d},
lwz:function lwz(d){this.a=d},
lwA:function lwA(d){this.a=d},
lqj:function lqj(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lq2:function lq2(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lpM:function lpM(d,e){this.a=d
this.b=e},
lqc:function lqc(d,e,f){this.a=d
this.b=e
this.c=f},
lpN:function lpN(d,e){this.a=d
this.b=e},
lvA:function lvA(d){this.a=d},
ltr:function ltr(d,e){this.a=d
this.b=e},
lvB:function lvB(d){this.a=d},
lvC:function lvC(d){this.a=d},
ltq:function ltq(d,e){this.a=d
this.b=e},
lvD:function lvD(){},
lvF:function lvF(d){this.a=d},
ltp:function ltp(d,e){this.a=d
this.b=e},
lvG:function lvG(d){this.a=d},
lvH:function lvH(d){this.a=d},
lto:function lto(d,e){this.a=d
this.b=e},
lwh:function lwh(d,e){this.a=d
this.b=e},
lvI:function lvI(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVe:function aVe(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c8Q:function c8Q(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jFY:function jFY(d){this.a=d},
jFP:function jFP(d,e){this.a=d
this.b=e},
aTV:function aTV(d,e){this.c=d
this.a=e},
c01:function c01(){this.d=$
this.c=this.a=null},
iMR:function iMR(d){this.a=d},
iMo:function iMo(d){this.a=d},
iLU:function iLU(d,e){this.a=d
this.b=e},
iMp:function iMp(d){this.a=d},
iLT:function iLT(d,e){this.a=d
this.b=e},
iMq:function iMq(d){this.a=d},
iLS:function iLS(d,e){this.a=d
this.b=e},
lNz:function lNz(d){this.a=d},
lMw:function lMw(d){this.a=d},
lLs:function lLs(d){this.a=d},
lLt:function lLt(d,e){this.a=d
this.b=e},
lLu:function lLu(d,e){this.a=d
this.b=e},
lKv:function lKv(){},
lKw:function lKw(d){this.a=d},
lLv:function lLv(d){this.a=d},
lLw:function lLw(d,e){this.a=d
this.b=e},
lLx:function lLx(d){this.a=d},
lKu:function lKu(d){this.a=d},
lLy:function lLy(d){this.a=d},
lLz:function lLz(d,e){this.a=d
this.b=e},
lKt:function lKt(d,e){this.a=d
this.b=e},
lLB:function lLB(d,e){this.a=d
this.b=e},
lLC:function lLC(d,e){this.a=d
this.b=e},
lKr:function lKr(d){this.a=d},
lKs:function lKs(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lMY:function lMY(){},
lEI:function lEI(){},
lGD:function lGD(d){this.a=d},
lH8:function lH8(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHK:function lHK(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHx:function lHx(d){this.a=d},
lHy:function lHy(d,e){this.a=d
this.b=e},
lG9:function lG9(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lGE:function lGE(d){this.a=d},
lGF:function lGF(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJs:function lJs(d,e,f){this.a=d
this.b=e
this.c=f},
lJi:function lJi(d){this.a=d},
lJj:function lJj(d){this.a=d},
lF2:function lF2(d,e){this.a=d
this.b=e},
Ho:function Ho(d,e){this.c=d
this.a=e},
bmd:function bmd(d,e){this.c=d
this.a=e},
jMM:function jMM(d){this.a=d},
dHN:function dHN(d,e,f){this.e=d
this.c=e
this.a=f},
dYl:function dYl(d,e,f,g){var _=this
_.A=d
_.A$=e
_.dy=f
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=g
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
c5_:function c5_(d,e,f){this.c=d
this.d=e
this.a=f},
chm:function chm(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
VK:function VK(d,e,f){this.c=d
this.d=e
this.a=f},
kt4:function kt4(d){this.a=d},
eot:function eot(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lUr:function lUr(){},
drg:function drg(d,e,f){this.c=d
this.d=e
this.a=f},
ix2:function ix2(d){this.a=d},
bri:function bri(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_p:function m_p(){},
m_4:function m_4(d){this.a=d},
lZu:function lZu(d){this.a=d},
lZv:function lZv(d){this.a=d},
lZw:function lZw(d){this.a=d},
m02:function m02(d,e){this.a=d
this.b=e},
lYG:function lYG(d){this.a=d},
lY2:function lY2(d){this.a=d},
lY4:function lY4(d){this.a=d},
lY3:function lY3(d){this.a=d},
HA:function HA(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
e40:function e40(d){this.d=d
this.c=this.a=null},
krX:function krX(d){this.a=d},
edH:function edH(d){this.a=d},
aT7:function aT7(d,e){this.d=d
this.a=e},
bRb:function bRb(d,e){this.c=d
this.a=e},
edy:function edy(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kNX:function kNX(d){this.a=d},
kNW:function kNW(d,e){this.a=d
this.b=e},
kNV:function kNV(d){this.a=d},
kNU:function kNU(d){this.a=d},
clV:function clV(d,e){this.c=d
this.a=e},
esz:function esz(){},
esA:function esA(){},
fva(d,e,f,g,h,i,j){return new E.Sv(g,j,d,i,!0,e,f,null,null,h,null)},
o3j(d){return B.a([d.e,d.f,d.c],y.d)}},I,E,K,Ay,Az,A6,D,O,AA,L,AB,P,A_,AC,G,AD,Q,A7,AE,A8,A0,AF,AG,AH,AI,A9,AJ,R,AK,X,U,AL,AM,AN,AO,AP,Y,Aa,AQ,AR,N,F,M,AS,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,B3,Ab,A1,B4,B5,B6,B7,B8,A2,Ac,A3,B9,Ad,Ba,Bb,Bc
J=c[1]
B=c[0]
C=c[2]
Ae=c[1050]
Af=c[1052]
Ag=c[1053]
Ah=c[1054]
Ai=c[1055]
Aj=c[557]
Z=c[371]
Ak=c[1064]
H=c[361]
Al=c[1116]
V=c[614]
A4=c[1063]
Am=c[1071]
W=c[1068]
An=c[1074]
Ao=c[1069]
Ap=c[1060]
Aq=c[1075]
Ar=c[408]
A5=c[792]
As=c[1066]
At=c[1077]
S=c[360]
Au=c[1085]
Av=c[456]
Aw=c[1025]
T=c[419]
Ax=c[738]
A=a.updateHolder(c[42],A)
I=c[1115]
E=c[69]
K=c[783]
Ay=c[916]
Az=c[1117]
A6=c[354]
D=c[245]
O=c[240]
AA=c[185]
L=c[989]
AB=c[325]
P=c[192]
A_=c[279]
AC=c[221]
G=c[986]
AD=c[352]
Q=c[220]
A7=c[992]
AE=c[991]
A8=c[178]
A0=c[210]
AF=c[1021]
AG=c[355]
AH=c[1018]
AI=c[1019]
A9=c[1020]
AJ=c[749]
R=c[347]
AK=c[997]
X=c[329]
U=c[372]
AL=c[455]
AM=c[1017]
AN=c[995]
AO=c[1042]
AP=c[254]
Y=c[263]
Aa=c[308]
AQ=c[1009]
AR=c[209]
N=c[364]
F=c[359]
M=c[381]
AS=c[275]
AT=c[236]
AU=c[1013]
AV=c[1014]
AW=c[228]
AX=c[1086]
AY=c[201]
AZ=c[1006]
B_=c[319]
B0=c[1030]
B1=c[1022]
B2=c[1023]
B3=c[1035]
Ab=c[272]
A1=c[608]
B4=c[1028]
B5=c[264]
B6=c[637]
B7=c[864]
B8=c[1037]
A2=c[1038]
Ac=c[1041]
A3=c[1039]
B9=c[1040]
Ad=c[218]
Ba=c[163]
Bb=c[1044]
Bc=c[173]
A.c_g.prototype={
p(){return new A.c_N()}}
A.c_N.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
ciH(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.a4v(C.aC,Ap.xa,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v)
u=w.c
u.toString
x=E.da(u)
if(x==null)x=$.d4()
u=w.a
return new O.qJ(u.c.a.c,u.d,new A.iE7(x),new A.iE9(w),L.lt,v)},
ciI(){return new AR.t7(new A.iEJ(this),new A.iEK(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iK5(this,d),null,this.a.c.a.c,null)}}
A.aUY.prototype={
h(d){return new B.n(C.dD,this.c,null)}}
A.dlR.prototype={
h(d){var x,w,v=null,u=E.da(d)
if(u==null)u=$.d4()
x=this.c
w=this.d
return F.C(B.a([F.R(new B.a6(!0,B.d(x,v,v,v,v,v,v,v,v,v,u.b.f.u(u.a.r),v,v,v,v,v),v),1),E.nbA(!0,v,v,new A.ih6(this),x,new R.ew(C.q.cs(w,60),C.q.a5(w,60),0))],y.p),C.h,v,C.b,C.j,12,v,v)}}
A.dx0.prototype={
aK(d){var x=new A.cc3(0,null,null,new B.be(),B.aT())
x.aI()
return x}}
A.V0.prototype={}
A.cc3.prototype={
eR(d){if(!(d.b instanceof A.V0))d.b=new A.V0(null,null,C.J)},
avC(d){return C.d.aM(this.h4(),0,new A.k91(d))},
b1(d){return C.d.aM(this.h4(),0,new A.k96(d))},
aV(d){return C.d.aM(this.h4(),0,new A.k94(d))},
aT(d){return this.avC(new A.k95(d))},
aZ(d){return this.avC(new A.k93(d))},
ce(d){var x=d.b
return d.aG(new B.E(x,this.avC(new A.k92(B.dp(null,x)))))},
bB(){var x,w,v,u,t,s,r,q,p=this,o=y.g,n=o.a(B.O.prototype.ga6.call(p)).b,m=p.h4()
for(x=H.a_(m,0,y.x),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=y.L,t=0;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
r=s.b
r.bo(new B.D(n,n,s.a===m.length-1?Math.max(0,o.a(B.O.prototype.ga6.call(p)).c-t):0,1/0),!0)
q=r.b
q.toString
u.a(q).a=new B.p(0,t)
q=r.fy
t+=(q==null?B.M(B.cB("RenderBox was not laid out: "+B.b_(r).N(0)+"#"+B.dc(r))):q).b}p.fy=o.a(B.O.prototype.ga6.call(p)).aG(new B.E(n,t))},
cM(d,e){return this.i_(d,e)},
J(d,e){return this.hO(d,e)}}
A.aVe.prototype={
p(){return new A.c8Q(this.$ti.l("c8Q<1>"))}}
A.c8Q.prototype={
h(d){var x,w,v,u,t,s,r=this,q=r.a.c,p=r.$ti,o=B.a([],p.l("o<YV<1>>"))
for(x=r.a.d,w=x.length,v=p.l("YV<1>"),u=0;u<w;++u){t=x[u]
o.push(new E.YV(t,r.a.e.$1(t),v))}s=r.d
if(s===$)s=r.d=r.a.f
return B.h(B.a([E.nzJ(s,new A.jFY(r),o,q,p.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aTV.prototype={
p(){return new A.c01()}}
A.c01.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=O.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bv(new A.iMR(this),null,this.gc_(),null)}}
A.Ho.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,B8.La),null,null),24,null)}}
A.bmd.prototype={
h(d){var x,w,v,u,t=null,s=E.da(d)
if(s==null)s=$.d4()
x=C.q.a5(C.d.ei(G.bh,new A.jMM(this)),3)
w=B.b3(x===0?999:1.5)
v=x===2
u=new B.ad(new B.ai(s.a.e,t,t,w,t,t,t,C.V),C.S,B.b9(t,v?7:8,t),t)
return B.b9(B.Q(v?A6.n3(0.785398,u):u,t,t),14,t)}}
A.dHN.prototype={
aK(d){var x=new A.dYl(this.e,null,new B.be(),B.aT())
x.aI()
x.sbp(null)
return x},
b_(d,e){var x=this.e
e.scEf(x)
return x}}
A.dYl.prototype={
scEf(d){if(d===this.A)return
this.A=d
this.ag()},
ia(d){return this.gL().b/2+this.A},
hp(d,e){return this.a2(C.aE,d,this.gc5()).b/2+this.A}}
A.c5_.prototype={
h(d){var x,w,v,u,t=null,s=E.da(d)
if(s==null)s=$.d4()
x=this.c
w=x?K.C4:K.r4
v=x?A1.fN:C.n
u=x?K.tu:t
x=x?K.tu:t
x=E.a4s(w,v,s.a,s.c,t,x).cuC(0,0)
return E.fX(t,!1,B.b9(t,this.d,t),t,w,x,999,!1,v,u)}}
A.chm.prototype={
h(d){var x=null
return A.fva(x,x,x,this.c,this.e,x,this.d)}}
A.VK.prototype={
xm(d){var x=d?this.a:null
return new B.aI(new A.kt4(this),x)},
xl(){return this.xm(!0)},
h(d){var x=null
return B.h(B.a([E.bFA(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),this.xm(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.eot.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.da(a9)
if(a8==null)a8=$.d4()
x=a8.a
w=$.dn()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.lUr())
s=t<=0?60:C.i.a1(R.Ts(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b.z
p=x.w
o=B.d(r.aX(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.cC(p,Z.a5),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=H.a_(u,0,y.bL),l=J.P(u.a),u=u.b,k=new H.a0(l,u),j=y.O,i=this.e,h=x.r,g=r.a===G.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.Z())
a0=d.a
a1=d.b
d=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
d=r.gcr()[B.b5(d)-1]
a2=r.aX(a1)
a3=""+a0
a4=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a5=(g?G.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1])[0]}else{a5=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a5=g?G.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1]}a6=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.bn(1,C.a8,new A.drg(a1/s,a4,new H.ax("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.u(a6.a===f&&a6.b===e&&a6.c===w?h:p),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new H.ax("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bn(1,C.a8,new B.di(new B.fZ(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.fss(B.h(B.a([o,F.R(F.C(m,C.k,A2.AG,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),L.iM)}}
A.drg.prototype={
h(d){var x=null
return B.Q(new B.u(14,x,new H.a5(new A.ix2(this),x),x),x,x)}}
A.bri.prototype={
gfi(){var x=this.d
return x===$?this.d=AA.zI(new A.m_p()):x},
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
return B.ae(E.ex1(new A.m_4(r),p,!1,y.y),$async$cG)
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
bv(d){return this.bmq(d)},
bmq(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cH2(d)},
cH2(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.d7){v=v.as
v=(v==null?w:v.ghT())===!0&&x.a.c.jz()}else v=u
else v=u
else v=u
if(v){AC.wp()
v=x.gfi()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n1x(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(G.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.fe(G.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i5(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=new D.e(n).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=0;u<4;++u){t=G.bJ[u]
s=new D.e(p.a.c.b.b)
r=t.a
v.push(new E.Od([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r],new A.m02(p,t),C.ap,o,new B.c4(A4.rq[r],o,o,o,o,o,o,o,o,o,o,o,o,o)))}v.push(new E.Od(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.lsv(p),C.ap,o,T.el))
v.push(new E.Od(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.gip(),C.ap,o,B2.C5))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=P.et()
v.push(new E.Od(s,p.gi9(),C.ap,A_.ie(r,new B.cG(C.cT,!P.et(),!1,!1,q,C.aO),!0),I.dD4))}E.ex0(x,v,n,w)},
giC(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.YW(E.AE(B.b6(V.h3,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,r),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+A_.ie(w,new B.cG(C.f8,!P.et(),!1,!1,v,C.aO),!0)
v=E.YW(E.AE(B.b6(AE.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,v),v)
r=v}return r},
jS(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a4v(B.a([E.kP(B.d(R.T(v).ghQ(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B1.v7,!1,t,s.gdU())],y.p),I.dDj,x,w,K.r5)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cD_)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bv(new A.lYG(this),null,this.a.c,null)}}
A.HA.prototype={
p(){return new A.e40(new B.fx(0,!0,null,null,null,B.a([],y.F),$.a4()))}}
A.e40.prototype={
m(){this.d.m()
this.R()},
h(d){var x,w,v,u,t=this,s=null,r=B.a2(d,C.aa,y.w).w.a.a<600?16:24,q=new A.krX(t),p=t.a,o=p.f
p=p.c
if(o){o=t.d
x=E.nzL(F.a3(q.$1(p),C.m,o,C.u,s,s,new B.K(r,r,r,96),s,s,s,!1,C.x),o)}else x=new B.n(new B.K(r,r,r,0),q.$1(p),s)
p=t.a.d
o=y.p
w=B.a([],o)
v=t.a.d
if(v!=null)w.push(v)
w.push(F.R(x,1))
u=t.a.e
if(u!=null)w.push(new R.ot(s,B.h(B.a([I.aAI,new B.n(new B.K(r,12,r,12),q.$1(u),s)],o),C.k,s,C.b,C.j,0,C.c),s))
return H.eq(!0,B.h(w,C.k,s,C.b,C.j,0,C.c),!0,!1,C.H,!0,p==null)}}
A.edH.prototype={
h(d){var x=null,w=E.da(d)
if(w==null)w=$.d4()
return B.J(x,x,x,F.C(B.a([E.fX(x,!1,B.b9(B.Q(B.b6(AZ.r7,x,x,w.a.r,x,x,x,x,x,x,x,18,x,x),x,x),36,x),x,K.lj,x,999,!1,A1.fN,x),new F.au(1,C.R,B.d("Stint",x,x,x,x,x,x,x,x,x,w.b.d,x,x,x,x,x),x)],y.p),C.h,x,C.b,C.j,12,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,"Stint",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.aT7.prototype={
h(d){return new B.a6(!0,E.nbo(A.oJE(this.d),null,36,null),null)}}
A.bRb.prototype={
p(){return new A.edy(new B.al(null,y.t))}}
A.edy.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=O.uy(x,v.a.c,$.oa1())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bv(new A.kNX(this),null,this.gfz().b,null)}}
A.clV.prototype={
p(){var x=null,w=y.D
return new A.bri(new F.cC(M.bw,$.a4()),new B.al(x,y.j),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.esz.prototype={
aU(d){var x,w,v
this.dM(d)
x=this.a3$
for(w=y.L;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dN()
x=this.a3$
for(w=y.L;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.esA.prototype={}
var z=a.updateTypes(["~(k0)","YS()","a4r(c)","r(r)","A(ha)","eH(c,D)","a5()","~(ew?)","~()","bX<~>()","ka<l>(c,D)","YU<~>(b(c))","HA(c)","a5(c,b?)","b4J()","co(c,x)","a4t(c,W<x>)","YR(c,ck)","zE<~>(fD)","atZ(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","fg(c)","~(el)","~(ek)","hv(c,D)","hv(c)","ho(c,b?)","~(en)","aTV(c)","~(eS)","l(ef)","~(ef)","l(r,ff)","b8(c,cC,~()?)","VK(c,iF<aX>)","r_(c)","r_(c,D)","k9<a8?>(c,b?)","a4w(b)","atY(c,b?)","b4M(c,ck)"])
A.iE7.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.z.u(w.a.w),C.a1,x,x,x,x)},
$S:59}
A.iE9.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?N.cf:N.eZ
x=v.cW(x)
v=t[0]
return E.okm(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.iEJ.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEK.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a,s=t.a.c.a.c.b.b
return F.C(B.a([F.R(E.Oi(C.ap,!1,e,!0,x,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,!1,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.AE(Aw.qb,f,!1,x,new D.e(t.a.c.a.c.b.b).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+32}
A.iK5.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iJs(x,v,this.b),null,v,null)},
$S:12}
A.iJs.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Task details",g="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",f="Estimate (minutes)",e="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",d="Sch\xe4tzung (Minuten)",a0="Priority",a1="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a2="Priorit\xe4t",a3=this.a,a4=this.b,a5=a3.a.c.a.c.jG(a4.b.a),a6=a3.a.c.a.c.x===G.h7,a7=B.a2(b1,C.aa,y.w).w,a8=a4.b,a9=a4.c?a4.jl(new D.e(a3.a.c.a.c.b.b)):C.dE,b0=B.d(new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
b0=E.b4t(C.aC,E.AE(Aq.FZ,a3.giv(),!1,i,R.T(b1).gdv()),b0)
if(a6)a7=a3.ciI()
else{a7=a7.a.a<600?1/0:i
x=a3.a.c.c
x.toString
w=P.et()
w=A_.ie(x,new B.cG(C.cT,!P.et(),!1,!1,w,C.aO),!0)
x=a4.ghT()?a3.a.c.gi9():i
w=new B.a7(C.aK,i,i,new B.u(a7,i,E.YW(E.BO(!1,B.d(new D.e(a3.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),As.pj,!1,i,x),w),i),i)
a7=w}x=new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=B.S(this.c,C.z)
w=w==null?i:w.gS()
w=(w==null?C.w:w).Z(1)
v=a3.a.c.a.c
u=v.x
v=v.b.b
t=y.p
v=B.a([E.nby(w>1.4,new A.iFQ(a3),u.a,x,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(v).pJ(a5.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],t))],t)
if(a6)v.push(a3.ciH())
else{x=E.cKp(i,B.d(a8.a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i)
w=new D.e(a3.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
w=E.Oi(C.ap,!1,a3.ged(),!0,a9.v(0,"title"),i,i,i,i,i,w,i,1,i,!1,new A.iFR(a3,a4),i,i,i,!1,i,i,i,i,i)
u=new D.e(a3.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.Oi(C.ap,!1,a3.giQ(),!0,i,i,i,i,i,i,u,i,7,3,!1,new A.iFS(a3,a4),i,i,i,!1,i,i,i,i,i)
s=new D.e(a3.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=E.nzr(a9.v(0,"due"),r,s,q,a4.gqG(),a8.f)
s=new D.e(a3.a.c.a.c.b.b).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d)
r=a9.v(0,"estimate")
p=C.q.G(a8.r,5,480)
o=a3.a.c.a.c.b.b
p=E.nzE(r,s,480,5,new A.iFU(a4,a8),new D.e(o).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d),5,p)
s=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
o=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
r=B.a([],y.i)
for(n=y.W,m=0;m<3;++m){l=L.j3[m]
k=new D.e(a3.a.c.a.c.b.b)
r.push(new E.Im(l,[k.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),k.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),k.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][l.a],i,n))}s=E.Ew(E.nzN(new A.iFV(a4,a8),r,o,a8.w,y.J),i,!0,i,i,i,s,!1,!1)
r=new D.e(a3.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
o=B.a([],t)
for(n=a8.x.a,m=0;m<3;++m){j=G.hQ[m]
k=new D.e(a3.a.c.a.c.b.b)
o.push(new E.bFe(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,n.k(0,j),new A.iFW(a4,j),i,i))}r=E.Ew(new B.a7(C.F,i,i,Aa.i3(o,M.av,8,8),i),i,!0,i,i,i,r,!1,!1)
o=a3.a.c.a.c.b.b
n=a8.z
o=B.a([new A.aUY(E.nzm(!1,B.d(new D.e(o).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iFX(a4,a8),a8.y),i),new A.aUY(E.nzQ(B.d(new D.e(o).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iFY(a4,a8),n),i)],t)
if(n)o.push(new A.aUY(new A.dlR(new D.e(a3.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a8.Q,new A.iFZ(a4),i),i))
C.d.D(v,B.a([new B.a7(C.F,i,i,x,i),w,u,new H.a5(new A.iG_(a3,a8,a9,a4),i),q,new B.a7(C.F,i,i,new B.u(220,i,p,i),i),s,r,E.b4z(o,i)],t))}return F.pL(!1,new A.HA(B.h(v,C.k,i,C.b,C.j,24,C.c),b0,a7,!0,720,i),new A.iG0(a3),y.X)},
$S:z+36}
A.iG0.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iFQ.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.ln[d]
x.W()
return null},
$S:2}
A.iFR.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iFS.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iG_.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=m.c
s=t.v(0,"project")
r=y.s
q=B.a([],r)
for(p=0;p<3;++p)q.push(G.bh[p].a)
o=m.d
n=y.N
q=E.nbq(x.a.c.a.c.gkX(),s,l,v,new A.iFj(o,u),q,u.d,n)
v=x.a.c.a.c.b.b
s=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=t.v(0,"assignee")
r=B.a([],r)
for(p=0;p<5;++p)r.push(G.bS[p].a)
return F.bc(M.L,B.a([new B.u(k,l,q,l),new B.u(k,l,E.nbq(x.a.c.a.c.gkU(),t,v,s,new A.iFk(o,u),r,u.e,n),l)],y.p),M.av,C.y,M.L,24,16,l)},
$S:z+5}
A.iFj.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFk.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iFU.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oz(C.i.a1(d))
x.W()}},
$S:91}
A.iFV.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+26}
A.iFW.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iFX.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:23}
A.iFY.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iFZ.prototype={
$1(d){var x=this.a
x.b=x.b.oE(d)
x.W()
return null},
$S:2}
A.ih6.prototype={
$1(d){if(d!=null)this.a.e.$1(d.a*60+d.b)},
$S:z+7}
A.kfp.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:4}
A.k91.prototype={
$2(d,e){return d+this.a.$1(e)},
$S:28}
A.k96.prototype={
$2(d,e){return Math.max(d,e.a2(C.aZ,this.a,e.gb8()))},
$S:28}
A.k94.prototype={
$2(d,e){return Math.max(d,e.a2(C.aw,this.a,e.gaF()))},
$S:28}
A.k95.prototype={
$1(d){return d.a2(C.bc,this.a,d.gbe())},
$S:30}
A.k93.prototype={
$1(d){return d.a2(C.ba,this.a,d.gbb())},
$S:30}
A.k92.prototype={
$1(d){return d.a2(C.aE,this.a,d.gc5()).b},
$S:30}
A.lln.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iT()},
$S:96}
A.llm.prototype={
$1(d){return A6.zF(new A.llc(this.a),C.ac,null,C.ac,y.H)},
$S:z+18}
A.llc.prototype={
$3(d,e,f){var x=this.a
return new B.bv(new A.lkY(x),null,x.a.c,null)},
$S:254}
A.lkY.prototype={
$2(d,e){return new H.a5(new A.lkJ(this.a),null)},
$S:z+13}
A.lkJ.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.ljR(w,x),new A.ljS(),new A.ljT(w),new A.ljU(w,x),462,new A.ljV(w),v,null,y.N)},
$S:z+10}
A.ljV.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.ljU.prototype={
$1(d){var x=this.a,w=x.gfi(),v=this.b
return w.rB(v?F.C(B.a([F.R(A.nPN(x),1),I.cCJ],y.p),C.k,null,C.b,C.j,0,null,null):A.nPN(x),v)},
$S:7}
A.ljS.prototype={
$1(d){return E.nbs(d,null,y.H)},
$S:z+11}
A.ljR.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new H.a5(new A.ljj(e,x),null),this.b)},
$S:89}
A.ljj.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_g(this.b,x,new H.ax(x,y.O))}return x},
$S:10}
A.ljT.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.b4t(C.aC,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return new A.HA(A.oFI(AS.oY(E.a4v(C.aC,Ae.Lb,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,w),!1,!1,!1,u)),t,w,!1,1136,w)},
$S:z+12}
A.leF.prototype={
$0(){return A.nPD(this.a)},
$S:0}
A.lg7.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lht.prototype={
$2(d,e){var x=null
return E.cKp(Al.a9U,B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lhy(e),!0,x)},
$S:303}
A.lhy.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lih.prototype={
$1(d){var x=this.a.a.c
new A.lgQ(d).$1(x.c)
x.W()
return null},
$S:1}
A.lgQ.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lii.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.lij.prototype={
$0(){var x=this.a.a.c
new A.lgP().$1(x.c)
x.W()
return null},
$S:0}
A.lgP.prototype={
$1(d){return d.a=L.fl},
$S:z+0}
A.lil.prototype={
$0(){var x=this.a.a.c
new A.lgO(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lgO.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lim.prototype={
$0(){var x=this.a.a.c
new A.lgN(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lgN.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lin.prototype={
$0(){return this.a},
$S:z+14}
A.lio.prototype={
$2(d,e){var x=this.a,w=x[e]
return new H.co(A.oyv(this.b,w,e<x.length-1),new H.ax("task-frame-row-"+w.a,y.O))},
$S:z+15}
A.l8u.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=new D.e(p.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),n=B.a([],y.r)
for(x=J.P(e),w=this.b,v=y.N,u=y.v;x.B();){t=x.gF()
s=p.a.c
r=B.mz(v)
r.D(0,s.d)
if(new S.lE(r,u).gaf(0)===0){t=w[t]
n.push(new Y.cV(t.a,q,t.c,q,q,q,q,q,!1,!1))}else n.push(w[t])}return E.ftG(new A.l8q(p),n,o)},
$S:z+16}
A.l8q.prototype={
$2(d,e){return E.AE(A5.nS,e.e,!1,null,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"))},
$S:z+17}
A.l90.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l91.prototype={
$0(){var x=this.a,w=this.b
return A.bpO(x,w,new A.l8H(x,w,this.c))},
$S:0}
A.l8H.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.l92.prototype={
$0(){return A.nPr(this.a,this.b)},
$S:0}
A.l7P.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+4}
A.l7Q.prototype={
$1(d){return d.y},
$S:z+4}
A.l7R.prototype={
$0(){var x=this.a,w=this.b
return A.bpO(x,w,new A.l7D(x,w,this.c))},
$S:0}
A.l7D.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.l7S.prototype={
$0(){return A.ej3(this.a,this.b)},
$S:0}
A.l7T.prototype={
$0(){return A.nPr(this.a,this.b)},
$S:0}
A.l9H.prototype={
$2(d,e){var x=this.a
return E.YW(E.AE(A5.nS,e.e,!1,null,x),x)},
$S:z+39}
A.lfT.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oH(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n1x(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lfH(w,v))},
$S:0}
A.lfH.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.lfh.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bh[w]
t.push(new E.YS(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Ho(new A.bmd(v.a,u),u),u,new A.lf8(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:182}
A.lf8.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lfi.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.lek.prototype={
$0(){return A.lad(this.a)},
$S:9}
A.lcJ.prototype={
$1(d){return new AP.fg(new A.lch(this.a,this.b),null)},
$S:z+20}
A.lch.prototype={
$2(d,e){return B.h(B.a([new H.a5(new A.lbR(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.lbR.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?k:x.gS()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.Z)
for(q=y.Y,p=0;p<3;++p){o=L.iV[p]
n=new D.e(x.a.c.b.b)
r.push(new E.BP(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.fuV(r,u,new A.lb8(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Q)
for(m=y.V,p=0;p<3;++p){o=L.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.BP(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.fuV(n,u,new A.lb9(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bh[p].a)
r=A.nSa(x.a.c.gkX(),r,new A.lba(t,q),m,t.c)
m=new D.e(x.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bS[p].a)
return F.bc(M.L,B.a([new B.u(v,k,s,k),new B.u(v,k,u,k),new B.u(v,k,r,k),new B.u(v,k,A.nSa(x.a.c.gkU(),m,new A.lbc(t,q),n,t.d),k)],y.p),M.av,C.y,M.L,16,24,k)},
$S:z+5}
A.lb8.prototype={
$1(d){return this.b.$1(new A.lap(this.a,d))},
$S:z+21}
A.lap.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lb9.prototype={
$1(d){return this.b.$1(new A.lao(this.a,d))},
$S:z+22}
A.lao.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lba.prototype={
$1(d){return this.b.$1(new A.lan(this.a,d))},
$S:17}
A.lan.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lbc.prototype={
$1(d){return this.b.$1(new A.lam(this.a,d))},
$S:17}
A.lam.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lcI.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.St(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lci(w,d)),E.BO(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lcj(this.a,w,d))],y.p)},
$S:195}
A.lci.prototype={
$0(){A.nPD(this.a)
this.b.$0()},
$S:0}
A.lcj.prototype={
$0(){var x=this.b.a.c
new A.lbS(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbS.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m3q.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+23}
A.mbs.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+24}
A.mbr.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbt.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.maX(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qe(r,v.gaf(r)-1))
w.push(E.St(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.maY(d)))
if(v.gf9(r))w.push(v.gb5(r))
return E.cKv(w,x,s)},
$S:z+2}
A.maX.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maY.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.m3Q.prototype={
$1(d){var x=this.b,w=this.c
if(d===!0){x=B.aR(x,y.N)
x.E(0,w)}else x=x.dW(B.cs([w],y.X))
return this.a.$1(x)},
$S:23}
A.lxA.prototype={
$1(d){var x=this.a.a.c
x.w=A7.eL[d]
x.W()
return null},
$S:2}
A.lxB.prototype={
$0(){return new H.a5(new A.lxh(this.a,this.b,this.c),null)},
$S:z+6}
A.lxh.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.C(B.a([F.R(i,1),new B.u(280,n,A.nQ4(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nQ4(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.da(m)
x=(m==null?$.d4():m).b
m=h.c
m.toString
m=E.da(m)
if(m==null)m=$.d4()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=AW.vc(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn4()
q=E.nzx(n,s,n,u.b,n,n,new D.e(i).ps(w,v),160,u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.x.u(m.a.w),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aX(v),n,n,n,n,n,n,n,n,n,x.e,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oV(w,v),n,n,n,n,n,n,n,n,n,x.w,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.C(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oB5(h,h.a.c.Q))
i=A.lsv(h)
m.push(E.BO(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),T.el,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oAj(h,l)
m=l?F.C(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.owp(h)
if(m==null){m=B.a([new A0.hI(A.nO0(h),150,8,n),A.nNW(h)],k)
if(o!=null)m.push(o)
m.push(A.nNm(h,220))}else{i=B.aL(A.nO0(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A0.hI(i,150,8,n),new A0.hI(B.a([A.nNW(h),A.nNm(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lr7.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lr8.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.da(p)
x=(p==null?$.d4():p).b.x
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=AY.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oZ(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:98}
A.lr9.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lqt.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lqs.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lsH.prototype={
$0(){return A.lrK(this.a)},
$S:9}
A.ls6.prototype={
$1(d){return new A.aTV(this.a.a.c,this.b)},
$S:z+27}
A.ls5.prototype={
$1(d){var x=null
return B.a([E.BO(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),T.el,!1,x,new A.lrW(this.a,d))],y.p)},
$S:200}
A.lrW.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lsR.prototype={
$0(){return A.lwq(this.a)},
$S:9}
A.lwX.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cKv(B.a([E.St(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lwz(d)),E.BO(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lwA(d))],y.p),x,v)},
$S:z+2}
A.lwz.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lwA.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lqj.prototype={
$0(){return this.blL()},
blL(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.maQ(new A.lqc(p,u,r),new A.lq2(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lq2.prototype={
$1(d){var x=this,w=x.f
return new A.aVe(x.b,x.c,x.d,x.e,new A.lpM(x.a,w),null,w.l("aVe<0>"))},
$S(){return this.f.l("aVe<0>(c)")}}
A.lpM.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lqc.prototype={
$1(d){var x=null
return B.a([E.BO(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lpN(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lpN.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lvA.prototype={
$1(d){var x=this.a
new A.ltr(x,d).$0()
x.W()
return null},
$S:z+28}
A.ltr.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lvB.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.lvC.prototype={
$1(d){var x=this.a
new A.ltq(x,d).$0()
x.W()
return null},
$S:8}
A.ltq.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lvD.prototype={
$1(d){return d.c},
$S:z+29}
A.lvF.prototype={
$1(d){var x=this.a
new A.ltp(x,d).$0()
x.W()
return null},
$S:z+30}
A.ltp.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lvG.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+31}
A.lvH.prototype={
$1(d){var x=this.a
new A.lto(x,d).$0()
x.W()
return null},
$S:8}
A.lto.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.lwh.prototype={
$1(d){var x,w=this.a.c
w.toString
x=this.b
return E.nzy(w,new B.cG(d,!x,!1,!1,x,C.aO))},
$S:1542}
A.lvI.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jFY.prototype={
$1(d){var x=this.a
x.n(new A.jFP(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jFP.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iMR.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qL(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nzs(!0,u,p.v(0,"start"),m,u,o,l,q.gpC(),n)
l=r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.q.cs(o,60)
o=C.q.a5(o,60)
o=E.nbA(!0,p.v(0,"end"),l,new A.iMo(t),u,new R.ew(m,o,0))
m=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.K)
for(x=y.z,w=0;w<3;++w){v=G.bh[w]
l.push(new E.BP(v.a,D.aW(v.b,s),x))}s=E.fuV(l,m,new A.iMp(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,o,s,E.Oi(C.ap,!1,u,!0,p.v(0,"note"),u,u,m,u,u,q,u,5,2,!1,new A.iMq(t),u,u,u,!1,u,u,u,u,u)],y.p),C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iMo.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gc_()
new A.iLU(x,d).$0()
w.W()}},
$S:z+7}
A.iLU.prototype={
$0(){var x=this.b
return this.a.gc_().c=x.a*60+x.b},
$S:0}
A.iMp.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLT(x,d).$0()
w.W()
return null},
$S:1}
A.iLT.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iMq.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLS(x,d).$0()
w.W()
return null},
$S:1}
A.iLS.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lNz.prototype={
$0(){return new H.a5(new A.lMw(this.a),null)},
$S:z+6}
A.lMw.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gS()
x=(a3==null?C.w:a3).Z(1)
w=a5.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===G.ao?"\u060c ":" \xb7 "
a3=this.a
t=a3.a.c.gnN()
s=new D.e(a3.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.T
q=B.a([],r)
if(t.length===0)q.push(new A.lLs(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lLt(a3,t[o]))
q.push(new A.lLu(a3,t))
n=new A.VK(s,q,AN.ik)
m=a3.a.c.gnZ()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(m.length===0)q.push(new A.lLv(a3))
for(p=H.a_(m,0,y.m),l=J.P(p.a),p=p.b,k=new H.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.Z())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lLw(j,a3))}q.push(new A.lLx(a3))
h=new A.VK(s,q,A3.nx)
g=a3.a.c.gmJ()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(g.length===0)q.push(new A.lLy(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lLz(g[o],a3))
f=new A.VK(s,q,A3.nz)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lLB(G.bS[o],a3))
e=new A.VK(s,r,A3.m8)
s=a3.a.c.jw(G.iQ)
d=O.lm(new A.lLC(a3,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.lMY()
a0=new H.co(A.oCW(a3),a3.w)
a1=new H.co(A.oDh(a3),a3.y)
r=a3.a.c.b.b
q=$.dn()
p=new D.e(r).gcr()[B.b5(q)-1]
l=r===G.ao?"\u060c ":" \xb7 "
q=new D.e(r).hI(q)
r=a3.c
r.toString
r=E.da(r)
if(r==null)r=$.d4()
k=a3.c
k.toString
k=E.da(k)
if(k==null)k=$.d4()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.x.u(k.a.w),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.da(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.d4():q).b.b,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([X.lT(a2,B.a([new X.fu(a2,a2,B.a([a0,C.an,a1],p))],y.S),A2.nX,U.dC,U.fE),A.oCb(a3,n,e,t.length!==0),F.C(B.a([F.R(s.$1(B.a([h,f],p)),1),F.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.iy(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:10}
A.lLs.prototype={
$0(){var x=null
return E.xD(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lLt.prototype={
$0(){return A.oCA(this.a,this.b)},
$S:43}
A.lLu.prototype={
$0(){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).nY(new B.aV(t,new A.lKv(),B.aM(t).l("aV<1>")).gaf(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.xD(I.foJ,new A.lKw(w),!1,v,u,x)},
$S:z+1}
A.lKv.prototype={
$1(d){return d.y},
$S:z+4}
A.lKw.prototype={
$0(){return this.a.bv(G.d7)},
$S:0}
A.lLv.prototype={
$0(){var x=null
return E.xD(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lLw.prototype={
$0(){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.xD(new A.Ho(new A.bmd(w,t),new H.ax("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nM(q)+A.nhG(s)+s.a.c.c4(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:43}
A.lLx.prototype={
$0(){var x=null,w=this.a
return E.xD(I.foU,new A.lKu(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+1}
A.lKu.prototype={
$0(){return this.a.bv(G.f9)},
$S:0}
A.lLy.prototype={
$0(){var x=null
return E.xD(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lLz.prototype={
$0(){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.xD(new A.Ho(Ah.C8,new H.ax("today-later-lead-"+w.a,y.O)),new A.lKt(v,w),!1,B.d(new D.e(u).gcr()[B.b5(w.f)-1]+A.nhG(v)+v.a.c.c4(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+1}
A.lKt.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLB.prototype={
$0(){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.xD(new A.aT7(x,new H.ax("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+1}
A.lLC.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=B.a([],y.T)
if(J.fh(r.a.c.z.a[0]))p.push(new A.lKr(r))
for(x=H.a_(r.a.c.z.a[0],0,y.n),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=this.b;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=t.b=null
t.b=s.a
t.a=s.b
p.push(new A.lKs(t,r,u,e))}return new A.VK(q,p,B9.pK)},
$S:z+33}
A.lKr.prototype={
$0(){var x=null
return E.xD(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lKs.prototype={
$0(){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=V.cW
break
case 1:x=AJ.lG
break
case 2:x=Ai.zc
break
case 3:x=B0.kC
break
default:x=t}x=B.b6(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).l5(q,v.cW(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oS(s,q)
return E.xD(new A.Ho(x,new H.ax("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.jF(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+1}
A.lMY.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lEI.prototype={
$3$level(d,e,f){var x=f?U.fE:U.m5
return X.lT(null,B.a([new X.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nX,U.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lGD.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+4}
A.lH8.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.ex1(new A.lHK(r,t,v.c,v.d),s,!1,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lHK.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.St(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.lHx(d))],y.p),i=o.c,h=C.i.G(i,1,1.6)
i=i>1.4?3:5
x=k.a.c.b.b
w=new D.e(x).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new E.Od(D.aW(q.b,p.b.b),new A.lHy(d,q),B.a([p.c4(q.d)],s),n,n))}return E.cKv(j,B.J(n,n,n,new B.t(new B.D(0,1/0,0,52*h*i+56),E.nzq(!0,v,x,w,n),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+2}
A.lHx.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lHy.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lG9.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).ob(s)
u=new D.e(u.a.c.b.b).oK(x)
t=w.e
t=w.d?t.r:t.w
return new B.hf(B.J(v,v,v,AD.cJ(C.F,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.Q.v6(t,Z.a5,44,1.1),v,C.U,v,v,v),Av.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lGE.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lGF.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.BO(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Am.G1,!1,A9.hH,s.goq())
s=u.b.length===0
x=s?t:u.c
w=E.kP(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),W.FY,!1,A9.i0,x)
if(u.d)v=A8.tq(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.BO(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),W.FX,!1,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lJs.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj7().length)
t=new D.e(o.a.c.b.b).aX(this.b)
v=o.a.c.b.b
s=new A.chm(new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lJi(o),Ac.w4)
r=new A.chm(new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lJj(o),Ac.w5)
q=new A.eot(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new AB.eb(F.C(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lJi.prototype={
$0(){return this.a.bv(G.d7)},
$S:0}
A.lJj.prototype={
$0(){return this.a.bv(G.f9)},
$S:0}
A.lF2.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.jMM.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.kt4.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=E.da(d)
if(p==null)p=$.d4()
x=y.p
w=B.a([],x)
for(v=H.a_(this.a.d,0,y.cq),u=J.P(v.a),v=v.b,t=new H.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.Z())
r=B.a([],x)
if(s.a>0)r.push(I.cCK)
r.push(s.b.$0())
C.d.D(w,r)}return E.fX(q,!1,new B.n(AL.cR,B.h(w,C.k,q,C.b,C.f,0,C.c),q),q,K.mV,q,p.r,!1,C.n,q)},
$S:z+34}
A.lUr.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ix2.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.c
if(u<=0)v=B7.oe
else{v=v.d?A1.fN:C.n
x=e.d
v=E.fX(w,!1,new B.u(14,C.i.G(x*u,14,x),w,w),w,K.C4,w,7,!1,v,w)}return E.fX(w,!1,new B.a7(Ar.be,w,w,v,w),w,K.r4,w,7,!1,C.n,w)},
$S:z+35}
A.m_p.prototype={
$1(d){return new E.a4w(d,null)},
$S:z+37}
A.m_4.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cKv(B.a([E.St(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lZu(d)),E.kP(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lZv(d)),E.BO(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lZw(d))],y.p),u,v)},
$S:z+2}
A.lZu.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZv.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZw.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m02.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lYG.prototype={
$2(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Settings",e="Add entry",d="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",a0="\u8a18\u9332\u3092\u8ffd\u52a0",a1="Eintrag hinzuf\xfcgen",a2="maya",a3="Fieldwork Studio",a4=this.a,a5=a4.a.c
if(!a5.f){a5=a5.b.b
x=B.d(new D.e(a5).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
return new A.HA(E.a4v(B.a([E.BO(!1,B.d(new D.e(a5).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,!1,g,new A.lY2(a4))],y.p),I.dDW,g,x,K.tu),g,g,!0,1136,g)}a5=B.a2(a6,C.aa,y.w).w.a.a
if(a5<600)a5=N.bl
else a5=a5<1024?N.cx:N.bM
w=a5===N.bl
a5=B.a([],y._)
for(x=H.a_(B.a([new B.v(a4.w,N.aG),new B.v(a4.x,N.bp),new B.v(a4.y,N.bp),new B.v(a4.z,N.aG)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new H.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=a4.a.c.b.b
a5.push(new E.a4x(r.a,new B.N(new D.e(t).gkh()[s].a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),new B.N(new D.e(t).gkh()[s].b,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),r.b))}x=a4.a.c
v=x.CW
u=B.a([],y.a)
for(q=0;q<4;++q){p=G.bJ[q]
t=p.a
o=A4.rq[t]
A:{if(G.f9===p&&w){t=new D.e(a4.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(G.o4===p&&w){t=new D.e(a4.a.c.b.b).j(f,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}n=new D.e(a4.a.c.b.b)
t=[n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j(f,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t]
break A}u.push(new E.Il(new B.c4(o,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}t=a4.a.c
o=t.r
n=t.as==null
if(w)m=!n||o===G.f9||o===G.o4
else m=!1
if(m)m=g
else{m=t.b.b
l=new D.e(m).j(e,d,a0,a1)
m=new D.e(m).j(e,d,a0,a1)
l=E.YW(E.nzw(T.el,A.lsv(a4),m),l)
m=l}l=A.lsv(a4)
k=t.b.b
l=E.BO(!1,B.d(new D.e(k).j(e,d,a0,a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),T.el,!1,g,l)
k=new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
t=t.cW(a2)
j=a4.a.c.cW(a2)
i=B.d(a4.a.c.cW(a2),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=a4.a.c
t=B.J(g,!0,g,E.xD(new A.aT7(j,g),new A.lY3(a4),!1,B.d(new D.e(h.b.b).j(a3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),i,g),!1,g,g,g,g,g,!0,g,!1,g,g,g,g,g,g,g,g,g,g,g,g,g,k+", "+t,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.o,g)
switch(h.r.a){case 0:k=A.oDy(a4)
break
case 1:k=A.ozZ(a4)
break
case 2:k=A.oAW(a4)
break
case 3:k=A.oAI(a4)
break
default:k=g}return E.nzX(new E.b4D(u,o.a,new A.lY4(a4),k,g,!1,I.fri,m,l,t,n,g),x.gpF(),v,a5)},
$S:12}
A.lY2.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(G.bj)
return null},
$S:0}
A.lY4.prototype={
$1(d){return this.a.bv(G.bJ[d])},
$S:2}
A.lY3.prototype={
$0(){return this.a.bv(G.o4)},
$S:0}
A.krX.prototype={
$1(d){var x=null
return new B.a7(C.aU,x,x,new B.t(new B.D(0,this.a.a.r,0,1/0),d,x),x)},
$S:25}
A.kNX.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz(),u=v.b,t=E.nnq(u.r,u.f,C.ae),s=E.nnq(u.r,u.f,C.I),r=x
switch(u.a.a){case 0:break
case 1:r=C.ae
break
case 2:r=C.I
break}return E.nzj(r,new A.kNW(w,u),s,!1,new A.clV(v,w.e),new B.lN(u.b.b,x,x),x,L.i9,t,"Stint")},
$S:z+38}
A.kNW.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oF(!0,q)
r=this.a
x=B.az(y.u,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kNU(r))}e.toString
return new O.ho(s,B.hy(Bc.Do(new AG.hx(x,e,t),new A.kNV(r)),q),t)},
$S:z+25}
A.kNV.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kNU.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a._instance_1u
x(A.c_N.prototype,"giv","cd",9)
var v
w(v=A.cc3.prototype,"gb8","b1",3)
w(v,"gaF","aV",3)
w(v,"gbe","aT",3)
w(v,"gbb","aZ",3)
x(v=A.bri.prototype,"gi9","hl",8)
x(v,"gip","ec",9)
x(v,"gkT","i5",8)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.k,[A.c_g,A.aVe,A.aTV,A.HA,A.bRb,A.clV])
v(B.m,[A.c_N,A.c8Q,A.c01,A.bri,A.e40,A.edy])
v(B.dV,[A.iE7,A.iE9,A.iK5,A.iJs,A.iG0,A.iG_,A.k91,A.k96,A.k94,A.lkY,A.lkJ,A.ljR,A.ljj,A.lht,A.lio,A.l8u,A.l8q,A.l9H,A.lch,A.lbR,A.m3q,A.lxh,A.lr8,A.lvG,A.lvI,A.iMR,A.lMw,A.lLC,A.lGE,A.lGF,A.lJs,A.lUr,A.ix2,A.lYG,A.kNX,A.kNW])
v(B.d7,[A.iEJ,A.iEK,A.iFQ,A.iFR,A.iFS,A.iFj,A.iFk,A.iFU,A.iFV,A.iFW,A.iFX,A.iFY,A.iFZ,A.ih6,A.kfp,A.k95,A.k93,A.k92,A.lln,A.llm,A.llc,A.ljV,A.ljU,A.ljS,A.ljT,A.lg7,A.lhy,A.lih,A.lgQ,A.lgP,A.lgO,A.lgN,A.l7P,A.l7Q,A.lfh,A.lcJ,A.lb8,A.lb9,A.lba,A.lbc,A.lcI,A.lbS,A.mbs,A.mbr,A.mbt,A.maX,A.m3Q,A.lxA,A.lqt,A.lqs,A.ls6,A.ls5,A.lwX,A.lq2,A.lpM,A.lqc,A.lvA,A.lvB,A.lvC,A.lvD,A.lvF,A.lvH,A.lwh,A.jFY,A.iMo,A.iMp,A.iMq,A.lKv,A.lMY,A.lEI,A.lGD,A.lHK,A.lG9,A.jMM,A.kt4,A.m_p,A.m_4,A.lY4,A.krX])
v(B.i,[A.aUY,A.dlR,A.Ho,A.bmd,A.c5_,A.chm,A.VK,A.eot,A.drg,A.edH,A.aT7])
u(A.dx0,B.dj)
u(A.V0,B.dO)
u(A.esz,B.I)
u(A.esA,A.esz)
u(A.cc3,A.esA)
v(B.dR,[A.leF,A.lii,A.lij,A.lil,A.lim,A.lin,A.l90,A.l91,A.l8H,A.l92,A.l7R,A.l7D,A.l7S,A.l7T,A.lfT,A.lfH,A.lf8,A.lfi,A.lek,A.lap,A.lao,A.lan,A.lam,A.lci,A.lcj,A.maY,A.lxB,A.lr7,A.lr9,A.lsH,A.lrW,A.lsR,A.lwz,A.lwA,A.lqj,A.lpN,A.ltr,A.ltq,A.ltp,A.lto,A.jFP,A.iLU,A.iLT,A.iLS,A.lNz,A.lLs,A.lLt,A.lLu,A.lKw,A.lLv,A.lLw,A.lLx,A.lKu,A.lLy,A.lLz,A.lKt,A.lLB,A.lKr,A.lKs,A.lH8,A.lHx,A.lHy,A.lJi,A.lJj,A.lF2,A.lZu,A.lZv,A.lZw,A.m02,A.lY2,A.lY3,A.kNV,A.kNU])
u(A.dHN,B.ba)
u(A.dYl,B.jU)
x(A.esz,B.ay)
w(A.esA,B.bj)})()
B.cy(b.typeUniverse,JSON.parse('{"c_g":{"k":[],"b":[]},"V0":{"dO":["I"],"e9":[],"fc":["I"],"eU":[]},"aVe":{"k":[],"b":[]},"aTV":{"k":[],"b":[]},"c01":{"m":["aTV"]},"VK":{"i":[],"b":[]},"bri":{"m":["clV"]},"HA":{"k":[],"b":[]},"bRb":{"k":[],"b":[]},"clV":{"k":[],"b":[]},"c_N":{"m":["c_g"]},"aUY":{"i":[],"b":[]},"dlR":{"i":[],"b":[]},"dx0":{"dj":[],"aU":[],"b":[]},"cc3":{"bj":["I","V0"],"I":[],"ay":["I","V0"],"O":[],"aY":[],"ay.1":"V0","bj.1":"V0","bj.0":"I","ay.0":"I"},"c8Q":{"m":["aVe<1>"]},"Ho":{"i":[],"b":[]},"bmd":{"i":[],"b":[]},"dHN":{"ba":[],"aU":[],"b":[]},"dYl":{"I":[],"bI":["I"],"O":[],"aY":[]},"c5_":{"i":[],"b":[]},"chm":{"i":[],"b":[]},"eot":{"i":[],"b":[]},"drg":{"i":[],"b":[]},"e40":{"m":["HA"]},"edH":{"i":[],"b":[]},"aT7":{"i":[],"b":[]},"edy":{"m":["bRb"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),g:x("D"),k:x("aX"),I:x("e2"),z:x("BP<l>"),V:x("BP<ek>"),Y:x("BP<el>"),W:x("Im<en>"),d:x("o<f>"),P:x("o<a4p>"),e:x("o<Od>"),a:x("o<Il>"),q:x("o<au2>"),K:x("o<BP<l>>"),Q:x("o<BP<ek>>"),Z:x("o<BP<el>>"),o:x("o<Sv>"),i:x("o<Im<en>>"),_:x("o<a4x>"),R:x("o<fM>"),r:x("o<cV>"),C:x("o<ej>"),U:x("o<+(dN<m<k>>,jv)>"),f:x("o<+(r,r)>"),F:x("o<ja>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),c:x("o<r?>"),T:x("o<b()>"),j:x("al<fk>"),D:x("al<m<k>>"),E:x("al<c01>"),t:x("al<bri>"),w:x("eT"),J:x("en"),b:x("+(dN<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),m:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),x:x("I"),u:x("h_"),G:x("ef"),N:x("l"),B:x("ek"),A:x("el"),v:x("lE<l>"),O:x("ax<l>"),l:x("b"),cq:x("b()"),L:x("V0"),y:x("A"),cb:x("r"),bL:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.cCJ=new E.au_(C.x,1,0,0,null)
I.aAI=new E.au_(C.y,1,0,0,null)
I.cCK=new E.au_(C.y,1,12,12,null)
I.cD_=new E.au3(null,56,10,null)
I.dCX=new B.c4(W.FU,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dvr=new B.j(57677,"Lucide","lucide_icons_flutter",!1)
I.dD4=new B.c4(I.dvr,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dDj=new B.c4(Ak.FV,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dDu=new B.c4(B3.v3,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dgw=new B.j(57614,"Lucide","lucide_icons_flutter",!1)
I.dDW=new B.c4(I.dgw,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.eVv=new B.u(null,96,null,null)
I.eXk=new Ad.oc(I.eVv,null)
I.fov=new A.c5_(!0,10,AK.kQ)
I.foB=new A.Ho(Ax.x9,null)
I.foJ=new A.Ho(Af.v6,AO.oR)
I.foU=new A.Ho(Ag.rb,null)
I.fri=new A.edH(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pgz","obi",()=>{var w,v,u,t,s=B.a([],B.L("o<dX>"))
for(w=K.aRN.gix(),w=w.gaO(w);w.B();){v=w.gF()
u=v.a
t=v.b.a[0]
v=A.o3j(E.nm4(u,C.ae))
s.push(B5.aBN(A.o3j(E.nm4(u,C.I)),u,t,v))}return s})
x($,"phi","obH",()=>$.obi())
x($,"peF","oa1",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.obH(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["pmYHVgStvMOSOLQboAUw54OYh68="]=a.current})($__dart_deferred_initializers__);