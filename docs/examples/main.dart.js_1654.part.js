((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ae,Af,Ag,Ah,Ai,Aj,Ak,Z,H,Al,V,A4,Am,W,An,Ao,Ap,Aq,Ar,A5,As,At,S,Au,Av,T,Aw,A={
nN4(d){var x,w,v,u,t=null,s=Q.we(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).aW(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aW(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.dS
break A}u=N.eR
break A}s=A.fuN(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,t,u,s)
x=d.a.c.b.b
v=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aW(p)
return B.a([s,A.fuN(t,t,new D.e(d.a.c.b.b).pX(o),v,t,t,x)],y.o)},
ovr(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpy(),t)
x=A.fuN(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,u,x)
break A}return x},
nMj(d,e,f){var x=null
return new A.dwK(B.a([E.bFm(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.fs4(new B.a7(C.aU,x,x,f,x),x)],y.p),x)},
nN_(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wc(d.a.c),t=d.a.c,s=t.b.b
return A.nMj(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.bFa(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).gl9(),Q.wd(t),null))},
nMq(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Estimate and actual time",k="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",j="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",i="Gesch\xe4tzte und tats\xe4chliche Zeit",h=new D.e(a1.a.c.b.b).j(l,k,j,i),g=y.p,f=B.a([],g),e=a1.a.c.glk().length,d=a1.a,a0=a1.c
if(e===0){g=new D.e(d.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
a0.toString
a0=E.d9(a0)
f.push(B.d(g,m,m,m,m,m,m,m,m,m,(a0==null?$.d3():a0).b.w,m,m,m,m,m))}else{e=new D.e(d.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
a0.toString
a0=E.d9(a0)
e=B.d(e,m,m,m,m,m,m,m,m,m,(a0==null?$.d3():a0).b.w,m,m,m,m,m)
d=new D.e(a1.a.c.b.b).j(l,k,j,i)
a0=B.a([],y.q)
for(x=Q.wa(a1.a.c),w=x.length,v=y.f,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=B.a([],v)
for(r=t.b,q=r.length,p=0;p<r.length;r.length===q||(0,B.H)(r),++p){o=r[p]
n=o.b
if(n!=null)s.push(new B.v(o.a/60,n/60))}a0.push(new E.atY(t.a,s))}x=a1.a.c
w=new D.e(x.b.b).gn4()
C.d.D(f,B.a([e,E.nyO(new A.keN(a1),a2,d,Q.wb(x),a0,w)],g))}return A.nMj(a1,h,B.h(f,C.k,m,C.b,C.j,12,C.c))},
oz0(d){var x=null
return AT.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.lkG(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lkH(d),y.H)},
oyq(d){return new A.ldY(d)},
nOH(d){var x
d.e.fJ(M.ds)
x=d.a.c
new A.lfr().$1(x.c)
x.W()},
nOR(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.c,m=o.gjo(),l=J.hg(d.a.c.z.a[3])&&n.gne()
o=d.a.c
x=o.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b4e(B.a([E.YS(E.AD(B.b6(AQ.qb,p,p,p,p,p,p,p,p,p,p,p,p,p),o.gdU(),!1,p,x),x),d.giB()],v),p,w)
t=new A.lgN()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(p,p,p,E.nyQ(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),p,new A.lhB(d)),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,x,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
w=A.oy9(d)
o=n.gj_()
s=d.a
if(o===0)o=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{o=s.c.b.b
o=new D.e(o).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(o).dI(n.gj_())+")"}w=E.kO(B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),W.G0,!1,p,w)
o=d.a.c
s=o.e
r=B.b6(s?V.es:Ao.tw,p,p,p,p,p,p,p,p,p,p,p,p,p)
o=o.b.b
o=B.a([x,A8.tq(w,p,p,8,E.kO(B.d(s?new D.e(o).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(o).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r,!1,p,new A.lhC(d)),8)],v)
if(n.gj_()>0){x=B.a([],v)
w=n.a
if(w!==L.fl)x.push(t.$2(new D.e(d.a.c.b.b).tk(w),new A.lhD(d)))
for(w=n.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c4(s),new A.lhF(d,s)))}for(w=n.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cW(s),new A.lhG(d,s)))}o.push(Aa.i3(x,M.av,8,8))}if(d.a.c.e)o.push(A.oxi(d))
x=d.a
if(l){x=x.c.b.b
w=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=A.oyq(d)
q=E.a4q(B.a([E.kO(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,r)],v),Ay.aCs,s,w,p)}else{x=x.c.b.b
w=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.a4q(C.aC,I.dCP,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),w,K.tu)}x=d.a.c
if(x.y!==L.ep){o=B.aL(o,y.l)
o.push(d.jR(new A.lhH(q)))
return E.naD(new A.Hx(B.h(o,C.k,p,C.b,C.j,16,C.c),u,p,!0,1136,p),x.gdU())}o=B.aL(o,y.l)
w=m.length
if(w===0)o.push(q)
else o.push(E.bFm(B.d(new D.e(d.a.c.b.b).oi(w),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!0))
return E.naD(new A.Hx(B_.t7(0,p,C.m,p,C.u,p,M.h5,p,p,p,!1,p,C.x,!1,B.a([new Ad.ob(B.h(o,C.k,p,C.b,C.j,16,C.c),p),Ba.Je(new A.lhI(m,d),m.length,p),I.eX0],v)),u,p,!1,1136,p),x.gdU())},
oxi(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nOa(d,S.fI(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.cJJ(p,B.d(new D.e(m.b.b).om(S.fI(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,K.a98),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bc(M.K,B.a([m,E.Sq(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x.gol())],w),M.ax,C.y,M.K,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.my(o)
q.D(0,r.d)
r=new S.lE(q,u).gaf(0)===0?p:s.d
v.push(new E.Ij(K.b5j,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),s.c,s.x,!1,p))}return B.h(B.a([x,E.nz_(v,new A.l7O(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
oxx(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=S.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hl(E.naw(q,q,C.n,x),q):new A.aSU(o.cW(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hH(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=d.a.c
u=m.e
t=u?q:Ax.afX
s=E.xD(new B.a6(!0,o,q),new A.l8k(d,e),x,v,w,t)
if(u)s=new B.cU(B.J(q,q,x,s,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=m.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
o=B.a([new Ab.ej(m,q,new A.l8l(d,n,e),!1,q),new Ab.ej(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.l8m(d,n),!0,q)],y.C)
r=E.nyT(d.a.c.e?s:new B.ac(C.aK,q,C.a0,C.m,B.a([s,new B.n(Aj.yY,A.oxG(d,n,p),q)],y.p),q),o)
if(!f)return r
return B.h(B.a([r,I.aAG],y.p),C.k,q,C.b,C.j,0,C.c)},
nOa(d,e){var x,w,v,u,t=null,s=e.gf6(e)&&J.n8(d.a.c.z.a[3],new A.l78(e)).cJ(0,new A.l79()),r=d.a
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
return B.a([new Y.cV(x,t,u,new A.l7a(d,e,s),t,t,t,t,!1,!1),new Y.cV(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,I.dDm,new A.l7b(d,e),t,t,t,t,!1,!1),new Y.cV(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,Au.TF,new A.l7c(d,e),t,t,t,t,!0,!1)],y.r)},
oxG(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===G.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.fti(new A.l90(t+s+f),A.nOa(d,e),u)},
bpA(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpA=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$bpA)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpA,w)},
nOv(d,e){return A.bpA(d,e,new A.lfc(d,e))},
eiI(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$eiI=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.ma3(null,new A.leB(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eiI)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpA(d,e,new A.leC(d,e,u)),$async$eiI)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$eiI,w)},
l9x(d){return A.oxT(d)},
oxT(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$l9x=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.ma3(new A.lc1(u,d),new A.lc2(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l9x)
case 2:return B.ap(null,w)}})
return B.aq($async$l9x,w)},
oy9(d){return new A.ldE(d)},
oEJ(d){return new H.a5(new A.m2K(d),null)},
ma3(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.maF(x,i))
if(v==null)v=C.aC
return E.o3q(new A.maG(e),g,v,w,i)}return E.ewE(new A.maH(d,h,e,f,i),g,!1,i)},
nRe(d,e,f,g,h){var x,w,v,u=null,t=B.a([],y.p)
for(x=g.length,w=0;w<g.length;g.length===x||(0,B.H)(g),++w){v=g[w]
t.push(new E.b4g(h.k(0,v),new A.m39(f,h,v),new B.N(d.$1(v),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,u))}return E.nyr(t,u,u,e)},
ozY(d){var x,w,v,u,t,s,r,q=null,p="Zeiterfassung",o=d.a.c,n=o.w
o=new D.e(o.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p)
x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?q:x.gR()
x=(x==null?C.w:x).Z(1)
w=y.p
v=B.a([],w)
for(u=0;u<2;++u){t=A7.eL[u]
s=new D.e(d.a.c.b.b)
v.push(new B.N([s.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),s.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][t.a],q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q))}r=E.naF(x>1.4,new A.lwU(d),n.a,o,v)
o=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
o=E.b4e(B.a([d.giB()],w),q,o)
return new A.Hx(d.jR(new A.lwV(r,d,n)),o,q,!0,1136,q)},
nP8(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qf(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.YS(E.AD(B.b6(AU.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lqr(d),!1,v,x),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new H.a5(new A.lqs(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.YS(E.AD(B.b6(AV.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lqt(d),!1,v,u),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
ozl(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.d9(a5)
if(a5==null)a5=$.d3()
x=a6.c
x.toString
x=E.d9(x)
w=(x==null?$.d3():x).a
x=a6.a.c
v=x.Q
u=x.ml(v)
if(u.length===0)return E.a4q(C.aC,At.tx,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4)
x=a6.a.c.pt(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nj(v),q=r.length,a5=a5.b.f,p=w.r,o=y.R,n=w.w,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).ni(l)
j=a6.a.c
i=j.b.b
h=i===G.ao?"\u060c ":" \xb7 "
j=new D.e(i).aW(j.hq(v)[B.b5(l)-1])
j=B.a([new B.bP(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaO(u),g=new B.mb(h,new A.lpM(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aW(f[3],d)
d=new D.e(d).fN(f[5])
a1=new D.e(a6.a.c.b.b).fN(f[1])
a2=a6.a.c
a3=a2.b.b===G.ao?"\u060c ":" \xb7 "
i.push(new E.YO(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.c4(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.Hl(new A.bm_(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aW(f[1]-f[5]),a4,a5.cC(p,Z.a5),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,a4))}s.push(E.nyy(B.h(i,C.k,a4,C.b,C.j,0,C.c),new B.N(a4,new B.bP(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),l))}return E.nym(s,x,B6.dF,!0,new A.lpN(a6,v),y.k)},
oA7(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kz(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.an(e),B.av(e),B.aF(e)+x,0,0,0,0)
w=d.a.c.hq(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.O(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcr()[B.b5(r.b)-1]+" "+new D.e(q).aW(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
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
u=B.a([new E.a4k(u,r)],y.P)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a6(!0,E.nyo(180*C.i.G(i/12,1,1.6),v,r,u),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
lr3(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lr3=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.E)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.ma3(new A.lrp(u,d),new A.lrq(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lr3)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n0G(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ap(null,w)}})
return B.aq($async$lr3,w)},
lrP(d){return new A.ls0(d)},
ozv(d){return new A.lsa(d)},
lvK(d){var x=0,w=B.ar(y.H),v
var $async$lvK=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.ewE(new A.lwg(d),v,!0,y.y),$async$lvK)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fd(G.bj)}return B.ap(null,w)}})
return B.aq($async$lvK,w)},
ngC(d,e,f,g,h,i,j){var x=null,w=f.$1(i),v=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=f.$1(i),t=d.c
t.toString
t=E.d9(t)
return B.J(x,!0,x,E.xD(x,new A.lpD(i,d,e,h,f,g,j),!1,x,v,B.d(u,x,x,x,x,x,x,x,x,x,(t==null?$.d3():t).b.w,x,x,x,x,x)),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,w)},
ozK(a0){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Fieldwork Studio",k="Sign out",j="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",i="Abmelden",h="Weekly target",g="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",f="Wochenziel",e=a0.a.c.b,d=a0.c
d.toString
d=E.d9(d)
x=(d==null?$.d3():d).a.at
d=a0.a.c
w=new D.e(d.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
d=d.cW("maya")
v=B.d(a0.a.c.cW("maya"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=a0.a.c.b.b
v=E.xD(new A.aSU(d,m),m,!1,B.d(new D.e(u).j(l,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",l),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v,m)
d=new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i)
t=B.b6(AX.ra,m,m,x,m,m,m,m,m,m,m,m,m,m)
u=B.d(new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i),m,m,m,m,m,m,m,m,m,B.dj(m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m),m,m,m,m,m)
s=y.p
r=E.b4k(B.a([v,B.J(m,!0,m,E.xD(new A.Hl(t,m),A.ozv(a0),!1,m,u,m),!1,m,m,m,m,m,!0,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)],s),B.d(w,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
w=a0.a.c.b.b
d=new D.e(w).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
w=A.ngC(a0,new D.e(w).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(w).gD2(),new A.luU(e),L.iw,e.a,y.h)
u=new D.e(a0.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=e.d
v=t==null?0:t
q=E.b4k(B.a([w,A.ngC(a0,u,new A.luV(a0),new A.luW(e),Bb.xn,v,y.cb),A.ngC(a0,new D.e(a0.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.luX(),new A.luZ(e),G.i7,e.b,y.G)],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=B.d(new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=e.e
p=E.b4k(B.a([new A.aUK(B.Q(E.nyx(new A.lv_(a0),60,5,new A.lv0(e),new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),1,u/60),m,m),m)],s),v)
v=new A.lvB(a0,P.et())
u=a0.a.c.b.b
d=new D.e(u).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
o=E.b4k(B.a([E.xD(m,m,!1,m,B.d(new D.e(u).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.f8)),E.xD(m,m,!1,m,B.d(new D.e(a0.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.cT))],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=new D.e(d).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
n=E.b4k(B.a([E.xD(I.fno,m,!1,m,B.d(new D.e(d).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),m,m,8,m,m,m,m,m,m,m,m,m,m,m,m),m)],s),B.d(v,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
v=B.d(new D.e(a0.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
return new A.Hx(new H.a5(new A.lv1(r,p,n,q,o,a0),m),E.b4e(B.a([a0.giB()],s),m,v),m,!0,1136,m)},
ngN(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
oCA(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b4e(B.a([E.YS(E.AD(B.b6(AM.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gip(),!1,x,w),w),new H.co(d.giB(),d.z)],y.p),x,v)
return new A.Hx(d.jR(new A.lMT(d)),v,x,!0,1136,x)},
oBd(d,e,f,g){var x=null,w=new A.lE1()
return B.h(B.a([w.$2(E.bFm(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.bFm(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1)),w.$3$level(B.iy(e.xl(),d.x,x,x),f.xl(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oBY(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj6()
v=B.aM(w).l("aU<1>")
u=B.aL(new B.aU(w,new A.lFX(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.d9(w)
t=(w==null?$.d3():w).a
w=d.c
w.toString
w=E.d9(w)
s=(w==null?$.d3():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gR()
q=(w==null?C.w:w).Z(1)
w=new A.lFt(d,j,s,x,t)
v=d.c
v.toString
v=B.S(v,C.z)
v=v==null?l:v.gR()
if(v==null)v=C.w
p=s.x
o=p.r
o.toString
o=v.Z(o)
v=C.i.G(q,1,1.35)
n=d.a
n=x?new D.e(n.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=y.p
p=F.C(B.a([new A.dHw(o*0.3,new A.c4o(x,10*v,AG.ny),l),new F.au(1,C.R,B.d(n,AI.m7,l,l,l,l,l,l,l,l,p.u(x?t.r:t.w),l,l,l,l,l),l)],m),C.di,l,C.b,C.j,8,C.aN,l)
v=d.a
if(x){v=v.c.b.b
v=D.aW(i.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
o=x?t.r:t.w
o=B.a([p,B.d(v,L.jg,l,l,l,l,l,l,l,l,s.e.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.c4(i.d)+A.ngN(d)+new D.e(d.a.c.b.b).on(j.a),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===G.lc&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).l3(r,v.cW(r.a[3])),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jw(C.eI)
k=O.lm(new A.lFY(w),d.a.c.a.e.$0(),k,y.k)}return new H.a5(new A.lFZ(d,u,new A.lGs(x,d,q,u),x,E.fs4(B.h(B.a([v,k],m),C.k,l,C.cU,C.j,8,C.c),AF.lb)),L.iL)},
oCj(d){var x=$.dl(),w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
return new H.a5(new A.lIM(d,d.a.c.jb(w),d.a.c.hq(w)),null)},
oBC(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.z.a[4]
o=o==null?q:o.b
x=e.a
w=p.c4(e.d)
v=D.aW(e.b,d.a.c.b.b)
p=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.d9(t)
t=B.dj(q,q,(t==null?$.d3():t).a.w,q,C.ki,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else t=q
t=B.d(v,q,q,q,q,q,q,q,q,q,t,q,q,q,q,q)
s=B.d(w,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
r=E.naw(q,q,C.n,u)
o=o===x?B.J(q,q,q,I.fni,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q):q
return new B.cU(B.J(q,q,u,E.xD(new B.a6(!0,new A.Hl(r,new H.aw("today-plan-lead-"+x,p)),q),new A.lEm(d,e),!1,s,t,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),new H.aw("plan-"+x,p))},
oIE(d){var x,w=C.A.lu(C.A.c7(d),B.f_("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mi(new B.nW(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mi(new B.nW(C.d.gb5(w)).gai(0))},
mXP(d){var x=0,w=B.ar(y.l),v
var $async$mXP=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o1p(),$async$mXP)
case 3:v=new A.bQC(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mXP,w)},
bZH:function bZH(d,e,f){this.c=d
this.d=e
this.a=f},
c_d:function c_d(){var _=this
_.e=_.d=$
_.c=_.a=null},
iDx:function iDx(d){this.a=d},
iDz:function iDz(d){this.a=d},
iE8:function iE8(d){this.a=d},
iE9:function iE9(d){this.a=d},
iJv:function iJv(d,e){this.a=d
this.b=e},
iIS:function iIS(d,e,f){this.a=d
this.b=e
this.c=f},
iFq:function iFq(d){this.a=d},
iFf:function iFf(d){this.a=d},
iFg:function iFg(d,e){this.a=d
this.b=e},
iFh:function iFh(d,e){this.a=d
this.b=e},
iFp:function iFp(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iEJ:function iEJ(d,e){this.a=d
this.b=e},
iEK:function iEK(d,e){this.a=d
this.b=e},
iFj:function iFj(d,e){this.a=d
this.b=e},
iFk:function iFk(d,e){this.a=d
this.b=e},
iFl:function iFl(d,e){this.a=d
this.b=e},
iFm:function iFm(d,e){this.a=d
this.b=e},
iFn:function iFn(d,e){this.a=d
this.b=e},
iFo:function iFo(d){this.a=d},
aUK:function aUK(d,e){this.c=d
this.a=e},
dly:function dly(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
igx:function igx(d){this.a=d},
keN:function keN(d){this.a=d},
dwK:function dwK(d,e){this.c=d
this.a=e},
UY:function UY(d,e,f){this.dH$=d
this.ae$=e
this.a=f},
cbq:function cbq(d,e,f,g,h){var _=this
_.cB$=d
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
k8p:function k8p(d){this.a=d},
k8u:function k8u(d){this.a=d},
k8s:function k8s(d){this.a=d},
k8t:function k8t(d){this.a=d},
k8r:function k8r(d){this.a=d},
k8q:function k8q(d){this.a=d},
lkH:function lkH(d){this.a=d},
lkG:function lkG(d){this.a=d},
lkw:function lkw(d){this.a=d},
lkh:function lkh(d){this.a=d},
lk2:function lk2(d){this.a=d},
lje:function lje(d){this.a=d},
ljd:function ljd(d,e){this.a=d
this.b=e},
ljb:function ljb(){},
lja:function lja(d,e){this.a=d
this.b=e},
liD:function liD(d,e){this.a=d
this.b=e},
ljc:function ljc(d){this.a=d},
ldY:function ldY(d){this.a=d},
lfr:function lfr(){},
lgN:function lgN(){},
lgS:function lgS(d){this.a=d},
lhB:function lhB(d){this.a=d},
lg9:function lg9(d){this.a=d},
lhC:function lhC(d){this.a=d},
lhD:function lhD(d){this.a=d},
lg8:function lg8(){},
lhF:function lhF(d,e){this.a=d
this.b=e},
lg7:function lg7(d){this.a=d},
lhG:function lhG(d,e){this.a=d
this.b=e},
lg6:function lg6(d){this.a=d},
lhH:function lhH(d){this.a=d},
lhI:function lhI(d,e){this.a=d
this.b=e},
l7O:function l7O(d,e){this.a=d
this.b=e},
l7K:function l7K(d){this.a=d},
l8k:function l8k(d,e){this.a=d
this.b=e},
l8l:function l8l(d,e,f){this.a=d
this.b=e
this.c=f},
l80:function l80(d,e,f){this.a=d
this.b=e
this.c=f},
l8m:function l8m(d,e){this.a=d
this.b=e},
l78:function l78(d){this.a=d},
l79:function l79(){},
l7a:function l7a(d,e,f){this.a=d
this.b=e
this.c=f},
l6X:function l6X(d,e,f){this.a=d
this.b=e
this.c=f},
l7b:function l7b(d,e){this.a=d
this.b=e},
l7c:function l7c(d,e){this.a=d
this.b=e},
l90:function l90(d){this.a=d},
lfc:function lfc(d,e){this.a=d
this.b=e},
lf0:function lf0(d,e){this.a=d
this.b=e},
leB:function leB(d){this.a=d},
ler:function ler(d,e){this.a=d
this.b=e},
leC:function leC(d,e,f){this.a=d
this.b=e
this.c=f},
ldE:function ldE(d){this.a=d},
lc2:function lc2(d,e){this.a=d
this.b=e},
lbB:function lbB(d,e){this.a=d
this.b=e},
lba:function lba(d,e,f){this.a=d
this.b=e
this.c=f},
las:function las(d,e){this.a=d
this.b=e},
l9J:function l9J(d,e){this.a=d
this.b=e},
lat:function lat(d,e){this.a=d
this.b=e},
l9I:function l9I(d,e){this.a=d
this.b=e},
lau:function lau(d,e){this.a=d
this.b=e},
l9H:function l9H(d,e){this.a=d
this.b=e},
law:function law(d,e){this.a=d
this.b=e},
l9G:function l9G(d,e){this.a=d
this.b=e},
lc1:function lc1(d,e){this.a=d
this.b=e},
lbC:function lbC(d,e){this.a=d
this.b=e},
lbD:function lbD(d,e,f){this.a=d
this.b=e
this.c=f},
lbb:function lbb(d){this.a=d},
m2K:function m2K(d){this.a=d},
maG:function maG(d){this.a=d},
maF:function maF(d,e){this.a=d
this.b=e},
maH:function maH(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
maa:function maa(d,e){this.a=d
this.b=e},
mab:function mab(d){this.a=d},
m39:function m39(d,e,f){this.a=d
this.b=e
this.c=f},
lwU:function lwU(d){this.a=d},
lwV:function lwV(d,e,f){this.a=d
this.b=e
this.c=f},
lwB:function lwB(d,e,f){this.a=d
this.b=e
this.c=f},
lqr:function lqr(d){this.a=d},
lqs:function lqs(d,e){this.a=d
this.b=e},
lqt:function lqt(d){this.a=d},
lpN:function lpN(d,e){this.a=d
this.b=e},
lpM:function lpM(d){this.a=d},
ls0:function ls0(d){this.a=d},
lrq:function lrq(d,e){this.a=d
this.b=e},
lrp:function lrp(d,e){this.a=d
this.b=e},
lrf:function lrf(d,e){this.a=d
this.b=e},
lsa:function lsa(d){this.a=d},
lwg:function lwg(d){this.a=d},
lvT:function lvT(d){this.a=d},
lvU:function lvU(d){this.a=d},
lpD:function lpD(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lpm:function lpm(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lp5:function lp5(d,e){this.a=d
this.b=e},
lpw:function lpw(d,e,f){this.a=d
this.b=e
this.c=f},
lp6:function lp6(d,e){this.a=d
this.b=e},
luU:function luU(d){this.a=d},
lsL:function lsL(d,e){this.a=d
this.b=e},
luV:function luV(d){this.a=d},
luW:function luW(d){this.a=d},
lsK:function lsK(d,e){this.a=d
this.b=e},
luX:function luX(){},
luZ:function luZ(d){this.a=d},
lsJ:function lsJ(d,e){this.a=d
this.b=e},
lv_:function lv_(d){this.a=d},
lv0:function lv0(d){this.a=d},
lsI:function lsI(d,e){this.a=d
this.b=e},
lvB:function lvB(d,e){this.a=d
this.b=e},
lv1:function lv1(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aV0:function aV0(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c8e:function c8e(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jFm:function jFm(d){this.a=d},
jFd:function jFd(d,e){this.a=d
this.b=e},
aTH:function aTH(d,e){this.c=d
this.a=e},
c_s:function c_s(){this.d=$
this.c=this.a=null},
iMg:function iMg(d){this.a=d},
iLO:function iLO(d){this.a=d},
iLj:function iLj(d,e){this.a=d
this.b=e},
iLP:function iLP(d){this.a=d},
iLi:function iLi(d,e){this.a=d
this.b=e},
iLQ:function iLQ(d){this.a=d},
iLh:function iLh(d,e){this.a=d
this.b=e},
lMT:function lMT(d){this.a=d},
lLQ:function lLQ(d){this.a=d},
lKM:function lKM(d){this.a=d},
lKN:function lKN(d,e){this.a=d
this.b=e},
lKO:function lKO(d,e){this.a=d
this.b=e},
lJP:function lJP(){},
lJQ:function lJQ(d){this.a=d},
lKP:function lKP(d){this.a=d},
lKQ:function lKQ(d,e){this.a=d
this.b=e},
lKR:function lKR(d){this.a=d},
lJO:function lJO(d){this.a=d},
lKS:function lKS(d){this.a=d},
lKT:function lKT(d,e){this.a=d
this.b=e},
lJN:function lJN(d,e){this.a=d
this.b=e},
lKV:function lKV(d,e){this.a=d
this.b=e},
lKW:function lKW(d,e){this.a=d
this.b=e},
lJL:function lJL(d){this.a=d},
lJM:function lJM(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lMh:function lMh(){},
lE1:function lE1(){},
lFX:function lFX(d){this.a=d},
lGs:function lGs(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lH3:function lH3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGR:function lGR(d){this.a=d},
lGS:function lGS(d,e){this.a=d
this.b=e},
lFt:function lFt(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lFY:function lFY(d){this.a=d},
lFZ:function lFZ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIM:function lIM(d,e,f){this.a=d
this.b=e
this.c=f},
lIC:function lIC(d){this.a=d},
lID:function lID(d){this.a=d},
lEm:function lEm(d,e){this.a=d
this.b=e},
Hl:function Hl(d,e){this.c=d
this.a=e},
bm_:function bm_(d,e){this.c=d
this.a=e},
jMa:function jMa(d){this.a=d},
dHw:function dHw(d,e,f){this.e=d
this.c=e
this.a=f},
dY0:function dY0(d,e,f,g){var _=this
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
c4o:function c4o(d,e,f){this.c=d
this.d=e
this.a=f},
cgI:function cgI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
VH:function VH(d,e,f){this.c=d
this.d=e
this.a=f},
kso:function kso(d){this.a=d},
eo7:function eo7(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lTL:function lTL(){},
dqY:function dqY(d,e,f){this.c=d
this.d=e
this.a=f},
iws:function iws(d){this.a=d},
br4:function br4(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZJ:function lZJ(){},
lZo:function lZo(d){this.a=d},
lYO:function lYO(d){this.a=d},
lYP:function lYP(d){this.a=d},
lYQ:function lYQ(d){this.a=d},
m_m:function m_m(d,e){this.a=d
this.b=e},
lY_:function lY_(d){this.a=d},
lXm:function lXm(d){this.a=d},
lXo:function lXo(d){this.a=d},
lXn:function lXn(d){this.a=d},
Hx:function Hx(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
e3F:function e3F(d){this.d=d
this.c=this.a=null},
krg:function krg(d){this.a=d},
edl:function edl(d){this.a=d},
aSU:function aSU(d,e){this.d=d
this.a=e},
bQC:function bQC(d,e){this.c=d
this.a=e},
edc:function edc(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kNg:function kNg(d){this.a=d},
kNf:function kNf(d,e){this.a=d
this.b=e},
kNe:function kNe(d){this.a=d},
kNd:function kNd(d){this.a=d},
clg:function clg(d,e){this.c=d
this.a=e},
esd:function esd(){},
ese:function ese(){},
fuN(d,e,f,g,h,i,j){return new E.Ss(g,j,d,i,!0,e,f,null,null,h,null)},
o2m(d){return B.a([d.e,d.f,d.c],y.d)}},I,E,K,Ax,Ay,A6,D,O,Az,L,AA,P,A_,AB,G,AC,AD,Q,A7,AE,A8,A0,AF,AG,AH,AI,A9,AJ,AK,R,X,U,AL,AM,AN,AO,AP,Y,Aa,AQ,AR,N,F,M,AS,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,B3,Ab,A1,B4,B5,B6,B7,B8,A2,Ac,A3,B9,Ad,Ba,Bb,Bc
J=c[1]
B=c[0]
C=c[2]
Ae=c[1050]
Af=c[1052]
Ag=c[1053]
Ah=c[1054]
Ai=c[1055]
Aj=c[557]
Ak=c[1064]
Z=c[371]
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
Av=c[1025]
T=c[419]
Aw=c[738]
A=a.updateHolder(c[42],A)
I=c[1115]
E=c[69]
K=c[783]
Ax=c[916]
Ay=c[1117]
A6=c[354]
D=c[245]
O=c[240]
Az=c[185]
L=c[989]
AA=c[326]
P=c[192]
A_=c[279]
AB=c[221]
G=c[986]
AC=c[352]
AD=c[456]
Q=c[220]
A7=c[992]
AE=c[991]
A8=c[178]
A0=c[210]
AF=c[1021]
AG=c[1018]
AH=c[355]
AI=c[1019]
A9=c[1020]
AJ=c[749]
AK=c[997]
R=c[347]
X=c[330]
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
B_=c[320]
B0=c[1030]
B1=c[1022]
B2=c[1023]
B3=c[1035]
Ab=c[273]
A1=c[608]
B4=c[1028]
B5=c[265]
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
A.bZH.prototype={
p(){return new A.c_d()}}
A.c_d.prototype={
gec(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new F.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new F.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.gec(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
cie(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.a4q(C.aC,Ap.x9,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v)
u=w.c
u.toString
x=E.d9(u)
if(x==null)x=$.d3()
u=w.a
return new O.qI(u.c.a.c,u.d,new A.iDx(x),new A.iDz(w),L.lt,v)},
cif(){return new AR.t6(new A.iE8(this),new A.iE9(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJv(this,d),null,this.a.c.a.c,null)}}
A.aUK.prototype={
h(d){return new B.n(C.dD,this.c,null)}}
A.dly.prototype={
h(d){var x,w,v=null,u=E.d9(d)
if(u==null)u=$.d3()
x=this.c
w=this.d
return F.C(B.a([F.R(new B.a6(!0,B.d(x,v,v,v,v,v,v,v,v,v,u.b.f.u(u.a.r),v,v,v,v,v),v),1),E.naH(!0,v,v,new A.igx(this),x,new R.ew(C.q.cs(w,60),C.q.a5(w,60),0))],y.p),C.h,v,C.b,C.j,12,v,v)}}
A.dwK.prototype={
aK(d){var x=new A.cbq(0,null,null,new B.bf(),B.aT())
x.aJ()
return x}}
A.UY.prototype={}
A.cbq.prototype={
eR(d){if(!(d.b instanceof A.UY))d.b=new A.UY(null,null,C.L)},
avs(d){return C.d.aM(this.h2(),0,new A.k8p(d))},
b1(d){return C.d.aM(this.h2(),0,new A.k8u(d))},
aU(d){return C.d.aM(this.h2(),0,new A.k8s(d))},
aT(d){return this.avs(new A.k8t(d))},
aZ(d){return this.avs(new A.k8r(d))},
ce(d){var x=d.b
return d.aG(new B.E(x,this.avs(new A.k8q(B.dm(null,x)))))},
bB(){var x,w,v,u,t,s,r,q,p=this,o=y.g,n=o.a(B.P.prototype.ga6.call(p)).b,m=p.h2()
for(x=H.a_(m,0,y.x),w=J.O(x.a),x=x.b,v=new H.a0(w,x),u=y.L,t=0;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
r=s.b
r.bn(new B.D(n,n,s.a===m.length-1?Math.max(0,o.a(B.P.prototype.ga6.call(p)).c-t):0,1/0),!0)
q=r.b
q.toString
u.a(q).a=new B.p(0,t)
q=r.fy
t+=(q==null?B.M(B.cB("RenderBox was not laid out: "+B.b_(r).N(0)+"#"+B.db(r))):q).b}p.fy=o.a(B.P.prototype.ga6.call(p)).aG(new B.E(n,t))},
cM(d,e){return this.i_(d,e)},
J(d,e){return this.hN(d,e)}}
A.aV0.prototype={
p(){return new A.c8e(this.$ti.l("c8e<1>"))}}
A.c8e.prototype={
h(d){var x,w,v,u,t,s,r=this,q=r.a.c,p=r.$ti,o=B.a([],p.l("o<YR<1>>"))
for(x=r.a.d,w=x.length,v=p.l("YR<1>"),u=0;u<w;++u){t=x[u]
o.push(new E.YR(t,r.a.e.$1(t),v))}s=r.d
if(s===$)s=r.d=r.a.f
return B.h(B.a([E.nyN(s,new A.jFm(r),o,q,p.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aTH.prototype={
p(){return new A.c_s()}}
A.c_s.prototype={
gc_(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dl()
v=O.ui(x.i(0,B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc_()
x.k1$=$.a4()
x.id$=0
this.S()},
h(d){return new B.bv(new A.iMg(this),null,this.gc_(),null)}}
A.Hl.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,B8.La),null,null),24,null)}}
A.bm_.prototype={
h(d){var x,w,v,u,t=null,s=E.d9(d)
if(s==null)s=$.d3()
x=C.q.a5(C.d.eh(G.bh,new A.jMa(this)),3)
w=B.b3(x===0?999:1.5)
v=x===2
u=new B.ad(new B.ah(s.a.e,t,t,w,t,t,t,C.V),C.S,B.b9(t,v?7:8,t),t)
return B.b9(B.Q(v?A6.n3(0.785398,u):u,t,t),14,t)}}
A.dHw.prototype={
aK(d){var x=new A.dY0(this.e,null,new B.bf(),B.aT())
x.aJ()
x.sbq(null)
return x},
b_(d,e){var x=this.e
e.scDJ(x)
return x}}
A.dY0.prototype={
scDJ(d){if(d===this.A)return
this.A=d
this.ag()},
ia(d){return this.gL().b/2+this.A},
hp(d,e){return this.a1(C.aE,d,this.gc5()).b/2+this.A}}
A.c4o.prototype={
h(d){var x,w,v,u,t=null,s=E.d9(d)
if(s==null)s=$.d3()
x=this.c
w=x?K.C4:K.r4
v=x?A1.fM:C.n
u=x?K.tu:t
x=x?K.tu:t
x=E.a4n(w,v,s.a,s.c,t,x).cu5(0,0)
return E.fX(t,!1,B.b9(t,this.d,t),t,w,x,999,!1,v,u)}}
A.cgI.prototype={
h(d){var x=null
return A.fuN(x,x,x,this.c,this.e,x,this.d)}}
A.VH.prototype={
xm(d){var x=d?this.a:null
return new B.aI(new A.kso(this),x)},
xl(){return this.xm(!0)},
h(d){var x=null
return B.h(B.a([E.bFm(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),this.xm(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.eo7.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.d9(a9)
if(a8==null)a8=$.d3()
x=a8.a
w=$.dl()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.lTL())
s=t<=0?60:C.i.a2(R.Tq(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b.z
p=x.w
o=B.d(r.aW(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.cC(p,Z.a5),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=H.a_(u,0,y.bL),l=J.O(u.a),u=u.b,k=new H.a0(l,u),j=y.O,i=this.e,h=x.r,g=r.a===G.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.Z())
a0=d.a
a1=d.b
d=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
d=r.gcr()[B.b5(d)-1]
a2=r.aW(a1)
a3=""+a0
a4=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a5=(g?G.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1])[0]}else{a5=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a5=g?G.cd[B.b5(a5)-1]:r.gcr()[B.b5(a5)-1]}a6=B.U(B.an(v),B.av(v),B.aF(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.bn(1,C.a8,new A.dqY(a1/s,a4,new H.aw("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.u(a6.a===f&&a6.b===e&&a6.c===w?h:p),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new H.aw("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bn(1,C.a8,new B.dh(new B.fZ(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.fs4(B.h(B.a([o,F.R(F.C(m,C.k,A2.AG,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),L.iM)}}
A.dqY.prototype={
h(d){var x=null
return B.Q(new B.u(14,x,new H.a5(new A.iws(this),x),x),x,x)}}
A.br4.prototype={
gfi(){var x=this.d
return x===$?this.d=Az.zI(new A.lZJ()):x},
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
return B.ae(E.ewE(new A.lZo(r),p,!1,y.y),$async$cH)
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
bv(d){return this.bm4(d)},
bm4(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cGv(d)},
cGv(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.d7){v=v.as
v=(v==null?w:v.ghS())===!0&&x.a.c.jz()}else v=u
else v=u
else v=u
if(v){AB.wp()
v=x.gfi()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.n0G(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(G.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===G.bj){u=v.a.c
u.fd(G.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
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
v.push(new E.O9([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r],new A.m_m(p,t),C.ap,o,new B.c4(A4.rq[r],o,o,o,o,o,o,o,o,o,o,o,o,o)))}v.push(new E.O9(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.lrP(p),C.ap,o,T.ek))
v.push(new E.O9(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.gip(),C.ap,o,B2.C5))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=P.et()
v.push(new E.O9(s,p.gi9(),C.ap,A_.id(r,new B.cG(C.cT,!P.et(),!1,!1,q,C.aO),!0),I.dCX))}E.ewD(x,v,n,w)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.YS(E.AD(B.b6(V.h3,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,r),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+A_.id(w,new B.cG(C.f8,!P.et(),!1,!1,v,C.aO),!0)
v=E.YS(E.AD(B.b6(AE.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,v),v)
r=v}return r},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a4q(B.a([E.kO(B.d(R.T(v).ghP(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B1.v7,!1,t,s.gdU())],y.p),I.dDb,x,w,K.r5)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cCS)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bv(new A.lY_(this),null,this.a.c,null)}}
A.Hx.prototype={
p(){return new A.e3F(new B.fx(0,!0,null,null,null,B.a([],y.F),$.a4()))}}
A.e3F.prototype={
m(){this.d.m()
this.S()},
h(d){var x,w,v,u,t=this,s=null,r=B.a2(d,C.ab,y.w).w.a.a<600?16:24,q=new A.krg(t),p=t.a,o=p.f
p=p.c
if(o){o=t.d
x=E.nyP(F.a3(q.$1(p),C.m,o,C.u,s,s,new B.K(r,r,r,96),s,s,s,!1,C.x),o)}else x=new B.n(new B.K(r,r,r,0),q.$1(p),s)
p=t.a.d
o=y.p
w=B.a([],o)
v=t.a.d
if(v!=null)w.push(v)
w.push(F.R(x,1))
u=t.a.e
if(u!=null)w.push(new R.ot(s,B.h(B.a([I.aAG,new B.n(new B.K(r,12,r,12),q.$1(u),s)],o),C.k,s,C.b,C.j,0,C.c),s))
return H.eq(!0,B.h(w,C.k,s,C.b,C.j,0,C.c),!0,!1,C.H,!0,p==null)}}
A.edl.prototype={
h(d){var x=null,w=E.d9(d)
if(w==null)w=$.d3()
return B.J(x,x,x,F.C(B.a([E.fX(x,!1,B.b9(B.Q(B.b6(AZ.r7,x,x,w.a.r,x,x,x,x,x,x,x,18,x,x),x,x),36,x),x,K.lj,x,999,!1,A1.fM,x),new F.au(1,C.R,B.d("Stint",x,x,x,x,x,x,x,x,x,w.b.d,x,x,x,x,x),x)],y.p),C.h,x,C.b,C.j,12,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,"Stint",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.aSU.prototype={
h(d){return new B.a6(!0,E.nav(A.oIE(this.d),null,36,null),null)}}
A.bQC.prototype={
p(){return new A.edc(new B.al(null,y.t))}}
A.edc.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=O.uy(x,v.a.c,$.o93())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.kNg(this),null,this.gfw().b,null)}}
A.clg.prototype={
p(){var x=null,w=y.D
return new A.br4(new F.cC(M.bv,$.a4()),new B.al(x,y.j),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.esd.prototype={
aX(d){var x,w,v
this.dM(d)
x=this.a3$
for(w=y.L;x!=null;){x.aX(d)
v=x.b
v.toString
x=w.a(v).ae$}},
az(){var x,w,v
this.dN()
x=this.a3$
for(w=y.L;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.ese.prototype={}
var z=a.updateTypes(["~(k0)","YO()","a4m(c)","r(r)","A(ha)","eH(c,D)","a5()","~(ew?)","~()","bX<~>()","ka<l>(c,D)","YQ<~>(b(c))","Hx(c)","a5(c,b?)","b4u()","co(c,x)","a4o(c,W<x>)","YN(c,ck)","zE<~>(fC)","atU(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","fg(c)","~(el)","~(ek)","hu(c,D)","hu(c)","ho(c,b?)","~(en)","aTH(c)","~(eS)","l(ef)","~(ef)","l(r,ff)","b8(c,cC,~()?)","VH(c,iF<aX>)","qZ(c)","qZ(c,D)","k9<a8?>(c,b?)","a4r(b)","atT(c,b?)","b4x(c,ck)"])
A.iDx.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.z.u(w.a.w),C.a1,x,x,x,x)},
$S:59}
A.iDz.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?N.cf:N.eZ
x=v.cW(x)
v=t[0]
return E.ojo(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.iE8.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iE9.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a,s=t.a.c.a.c.b.b
return F.C(B.a([F.R(E.Oe(C.ap,!1,e,!0,x,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,!1,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.AD(Av.qc,f,!1,x,new D.e(t.a.c.a.c.b.b).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+32}
A.iJv.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iIS(x,v,this.b),null,v,null)},
$S:11}
A.iIS.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Task details",g="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",f="Estimate (minutes)",e="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",d="Sch\xe4tzung (Minuten)",a0="Priority",a1="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a2="Priorit\xe4t",a3=this.a,a4=this.b,a5=a3.a.c.a.c.jG(a4.b.a),a6=a3.a.c.a.c.x===G.h7,a7=B.a2(b1,C.ab,y.w).w,a8=a4.b,a9=a4.c?a4.jl(new D.e(a3.a.c.a.c.b.b)):C.dE,b0=B.d(new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
b0=E.b4e(C.aC,E.AD(Aq.FZ,a3.giv(),!1,i,R.T(b1).gdv()),b0)
if(a6)a7=a3.cif()
else{a7=a7.a.a<600?1/0:i
x=a3.a.c.c
x.toString
w=P.et()
w=A_.id(x,new B.cG(C.cT,!P.et(),!1,!1,w,C.aO),!0)
x=a4.ghS()?a3.a.c.gi9():i
w=new B.a7(C.aK,i,i,new B.u(a7,i,E.YS(E.BM(!1,B.d(new D.e(a3.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),As.pk,!1,i,x),w),i),i)
a7=w}x=new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=B.S(this.c,C.z)
w=w==null?i:w.gR()
w=(w==null?C.w:w).Z(1)
v=a3.a.c.a.c
u=v.x
v=v.b.b
t=y.p
v=B.a([E.naF(w>1.4,new A.iFf(a3),u.a,x,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(v).pH(a5.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],t))],t)
if(a6)v.push(a3.cie())
else{x=E.cJJ(i,B.d(a8.a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i)
w=new D.e(a3.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
w=E.Oe(C.ap,!1,a3.gec(),!0,a9.v(0,"title"),i,i,i,i,i,w,i,1,i,!1,new A.iFg(a3,a4),i,i,i,!1,i,i,i,i,i)
u=new D.e(a3.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.Oe(C.ap,!1,a3.giP(),!0,i,i,i,i,i,i,u,i,7,3,!1,new A.iFh(a3,a4),i,i,i,!1,i,i,i,i,i)
s=new D.e(a3.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=E.nyv(a9.v(0,"due"),r,s,q,a4.gqF(),a8.f)
s=new D.e(a3.a.c.a.c.b.b).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d)
r=a9.v(0,"estimate")
p=C.q.G(a8.r,5,480)
o=a3.a.c.a.c.b.b
p=E.nyI(r,s,480,5,new A.iFj(a4,a8),new D.e(o).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d),5,p)
s=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
o=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
r=B.a([],y.i)
for(n=y.W,m=0;m<3;++m){l=L.j3[m]
k=new D.e(a3.a.c.a.c.b.b)
r.push(new E.Il(l,[k.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),k.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),k.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][l.a],i,n))}s=E.Et(E.nyR(new A.iFk(a4,a8),r,o,a8.w,y.J),i,!0,i,i,i,s,!1,!1)
r=new D.e(a3.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
o=B.a([],t)
for(n=a8.x.a,m=0;m<3;++m){j=G.hP[m]
k=new D.e(a3.a.c.a.c.b.b)
o.push(new E.bF0(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,n.k(0,j),new A.iFl(a4,j),i,i))}r=E.Et(new B.a7(C.F,i,i,Aa.i3(o,M.av,8,8),i),i,!0,i,i,i,r,!1,!1)
o=a3.a.c.a.c.b.b
n=a8.z
o=B.a([new A.aUK(E.nyq(!1,B.d(new D.e(o).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iFm(a4,a8),a8.y),i),new A.aUK(E.nyU(B.d(new D.e(o).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.iFn(a4,a8),n),i)],t)
if(n)o.push(new A.aUK(new A.dly(new D.e(a3.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a8.Q,new A.iFo(a4),i),i))
C.d.D(v,B.a([new B.a7(C.F,i,i,x,i),w,u,new H.a5(new A.iFp(a3,a8,a9,a4),i),q,new B.a7(C.F,i,i,new B.u(220,i,p,i),i),s,r,E.b4k(o,i)],t))}return F.pL(!1,new A.Hx(B.h(v,C.k,i,C.b,C.j,24,C.c),b0,a7,!0,720,i),new A.iFq(a3),y.X)},
$S:z+36}
A.iFq.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iFf.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.ln[d]
x.W()
return null},
$S:2}
A.iFg.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iFh.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iFp.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gR()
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
q=E.nax(x.a.c.a.c.gkX(),s,l,v,new A.iEJ(o,u),q,u.d,n)
v=x.a.c.a.c.b.b
s=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=t.v(0,"assignee")
r=B.a([],r)
for(p=0;p<5;++p)r.push(G.bT[p].a)
return F.bc(M.K,B.a([new B.u(k,l,q,l),new B.u(k,l,E.nax(x.a.c.a.c.gkU(),t,v,s,new A.iEK(o,u),r,u.e,n),l)],y.p),M.av,C.y,M.K,24,16,l)},
$S:z+5}
A.iEJ.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iEK.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.iFj.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oy(C.i.a2(d))
x.W()}},
$S:92}
A.iFk.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d)
x.W()
return null},
$S:z+26}
A.iFl.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iFm.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:22}
A.iFn.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iFo.prototype={
$1(d){var x=this.a
x.b=x.b.oD(d)
x.W()
return null},
$S:2}
A.igx.prototype={
$1(d){if(d!=null)this.a.e.$1(d.a*60+d.b)},
$S:z+7}
A.keN.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:4}
A.k8p.prototype={
$2(d,e){return d+this.a.$1(e)},
$S:28}
A.k8u.prototype={
$2(d,e){return Math.max(d,e.a1(C.aZ,this.a,e.gb8()))},
$S:28}
A.k8s.prototype={
$2(d,e){return Math.max(d,e.a1(C.aw,this.a,e.gaE()))},
$S:28}
A.k8t.prototype={
$1(d){return d.a1(C.bc,this.a,d.gbe())},
$S:30}
A.k8r.prototype={
$1(d){return d.a1(C.ba,this.a,d.gbb())},
$S:30}
A.k8q.prototype={
$1(d){return d.a1(C.aE,this.a,d.gc5()).b},
$S:30}
A.lkH.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.lkG.prototype={
$1(d){return A6.zF(new A.lkw(this.a),C.ac,null,C.ac,y.H)},
$S:z+18}
A.lkw.prototype={
$3(d,e,f){var x=this.a
return new B.bv(new A.lkh(x),null,x.a.c,null)},
$S:245}
A.lkh.prototype={
$2(d,e){return new H.a5(new A.lk2(this.a),null)},
$S:z+13}
A.lk2.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.lja(w,x),new A.ljb(),new A.ljc(w),new A.ljd(w,x),462,new A.lje(w),v,null,y.N)},
$S:z+10}
A.lje.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.ljd.prototype={
$1(d){var x=this.a,w=x.gfi(),v=this.b
return w.rB(v?F.C(B.a([F.R(A.nOR(x),1),I.cCB],y.p),C.k,null,C.b,C.j,0,null,null):A.nOR(x),v)},
$S:7}
A.ljb.prototype={
$1(d){return E.naz(d,null,y.H)},
$S:z+11}
A.lja.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new H.a5(new A.liD(e,x),null),this.b)},
$S:88}
A.liD.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bZH(this.b,x,new H.aw(x,y.O))}return x},
$S:9}
A.ljc.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.b4e(C.aC,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.ep&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return new A.Hx(A.oEJ(AS.oY(E.a4q(C.aC,Ae.Lb,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,w),!1,!1,!1,u)),t,w,!1,1136,w)},
$S:z+12}
A.ldY.prototype={
$0(){return A.nOH(this.a)},
$S:0}
A.lfr.prototype={
$1(d){return d.lm()},
$S:z+0}
A.lgN.prototype={
$2(d,e){var x=null
return E.cJJ(Al.a9S,B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lgS(e),!0,x)},
$S:300}
A.lgS.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lhB.prototype={
$1(d){var x=this.a.a.c
new A.lg9(d).$1(x.c)
x.W()
return null},
$S:1}
A.lg9.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lhC.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.lhD.prototype={
$0(){var x=this.a.a.c
new A.lg8().$1(x.c)
x.W()
return null},
$S:0}
A.lg8.prototype={
$1(d){return d.a=L.fl},
$S:z+0}
A.lhF.prototype={
$0(){var x=this.a.a.c
new A.lg7(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lg7.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lhG.prototype={
$0(){var x=this.a.a.c
new A.lg6(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lg6.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+0}
A.lhH.prototype={
$0(){return this.a},
$S:z+14}
A.lhI.prototype={
$2(d,e){var x=this.a,w=x[e]
return new H.co(A.oxx(this.b,w,e<x.length-1),new H.aw("task-frame-row-"+w.a,y.O))},
$S:z+15}
A.l7O.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=new D.e(p.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),n=B.a([],y.r)
for(x=J.O(e),w=this.b,v=y.N,u=y.v;x.B();){t=x.gF()
s=p.a.c
r=B.my(v)
r.D(0,s.d)
if(new S.lE(r,u).gaf(0)===0){t=w[t]
n.push(new Y.cV(t.a,q,t.c,q,q,q,q,q,!1,!1))}else n.push(w[t])}return E.fti(new A.l7K(p),n,o)},
$S:z+16}
A.l7K.prototype={
$2(d,e){return E.AD(A5.nS,e.e,!1,null,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"))},
$S:z+17}
A.l8k.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l8l.prototype={
$0(){var x=this.a,w=this.b
return A.bpA(x,w,new A.l80(x,w,this.c))},
$S:0}
A.l80.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.l8m.prototype={
$0(){return A.nOv(this.a,this.b)},
$S:0}
A.l78.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+4}
A.l79.prototype={
$1(d){return d.y},
$S:z+4}
A.l7a.prototype={
$0(){var x=this.a,w=this.b
return A.bpA(x,w,new A.l6X(x,w,this.c))},
$S:0}
A.l6X.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l7b.prototype={
$0(){return A.eiI(this.a,this.b)},
$S:0}
A.l7c.prototype={
$0(){return A.nOv(this.a,this.b)},
$S:0}
A.l90.prototype={
$2(d,e){var x=this.a
return E.YS(E.AD(A5.nS,e.e,!1,null,x),x)},
$S:z+39}
A.lfc.prototype={
$0(){var x=null,w=this.a,v=w.a.c.oG(this.b),u=w.gfi(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.n0G(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lf0(w,v))},
$S:0}
A.lf0.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.leB.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bh[w]
t.push(new E.YO(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Hl(new A.bm_(v.a,u),u),u,new A.ler(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:184}
A.ler.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.leC.prototype={
$0(){return this.a.a.c.ov(this.b,this.c)},
$S:0}
A.ldE.prototype={
$0(){return A.l9x(this.a)},
$S:10}
A.lc2.prototype={
$1(d){return new AP.fg(new A.lbB(this.a,this.b),null)},
$S:z+20}
A.lbB.prototype={
$2(d,e){return B.h(B.a([new H.a5(new A.lba(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:121}
A.lba.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?k:x.gR()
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
r.push(new E.BN(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.fux(r,u,new A.las(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Q)
for(m=y.V,p=0;p<3;++p){o=L.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.BN(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.fux(n,u,new A.lat(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bh[p].a)
r=A.nRe(x.a.c.gkX(),r,new A.lau(t,q),m,t.c)
m=new D.e(x.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bT[p].a)
return F.bc(M.K,B.a([new B.u(v,k,s,k),new B.u(v,k,u,k),new B.u(v,k,r,k),new B.u(v,k,A.nRe(x.a.c.gkU(),m,new A.law(t,q),n,t.d),k)],y.p),M.av,C.y,M.K,16,24,k)},
$S:z+5}
A.las.prototype={
$1(d){return this.b.$1(new A.l9J(this.a,d))},
$S:z+21}
A.l9J.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lat.prototype={
$1(d){return this.b.$1(new A.l9I(this.a,d))},
$S:z+22}
A.l9I.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lau.prototype={
$1(d){return this.b.$1(new A.l9H(this.a,d))},
$S:17}
A.l9H.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.law.prototype={
$1(d){return this.b.$1(new A.l9G(this.a,d))},
$S:17}
A.l9G.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lc1.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Sq(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lbC(w,d)),E.BM(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lbD(this.a,w,d))],y.p)},
$S:187}
A.lbC.prototype={
$0(){A.nOH(this.a)
this.b.$0()},
$S:0}
A.lbD.prototype={
$0(){var x=this.b.a.c
new A.lbb(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbb.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.m2K.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+23}
A.maG.prototype={
$1(d){var x=null
return F.a3(this.a.$1(d),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+24}
A.maF.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maH.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.maa(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a3(u.c.$1(d),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qd(r,v.gaf(r)-1))
w.push(E.Sq(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.mab(d)))
if(v.gf6(r))w.push(v.gb5(r))
return E.cJP(w,x,s)},
$S:z+2}
A.maa.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mab.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.m39.prototype={
$1(d){var x=this.b,w=this.c
if(d===!0){x=B.aR(x,y.N)
x.E(0,w)}else x=x.dW(B.cs([w],y.X))
return this.a.$1(x)},
$S:22}
A.lwU.prototype={
$1(d){var x=this.a.a.c
x.w=A7.eL[d]
x.W()
return null},
$S:2}
A.lwV.prototype={
$0(){return new H.a5(new A.lwB(this.a,this.b,this.c),null)},
$S:z+6}
A.lwB.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.C(B.a([F.R(i,1),new B.u(280,n,A.nP8(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nP8(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.d9(m)
x=(m==null?$.d3():m).b
m=h.c
m.toString
m=E.d9(m)
if(m==null)m=$.d3()
i=h.a.c
w=i.jb(i.Q)
i=h.a.c
v=i.b.e
u=AW.vc(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn4()
q=E.nyB(n,s,n,u.b,n,n,new D.e(i).ps(w,v),160,u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.x.u(m.a.w),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aW(v),n,n,n,n,n,n,n,n,n,x.e,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oU(w,v),n,n,n,n,n,n,n,n,n,x.w,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.C(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oA7(h,h.a.c.Q))
i=A.lrP(h)
m.push(E.BM(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),T.ek,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.ozl(h,l)
m=l?F.C(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.ovr(h)
if(m==null){m=B.a([new A0.hI(A.nN4(h),150,8,n),A.nN_(h)],k)
if(o!=null)m.push(o)
m.push(A.nMq(h,220))}else{i=B.aL(A.nN4(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A0.hI(i,150,8,n),new A0.hI(B.a([A.nN_(h),A.nMq(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lqr.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lqs.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.d9(p)
x=(p==null?$.d3():p).b.x
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=AY.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oY(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:97}
A.lqt.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lpN.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:116}
A.lpM.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.ls0.prototype={
$0(){return A.lr3(this.a)},
$S:10}
A.lrq.prototype={
$1(d){return new A.aTH(this.a.a.c,this.b)},
$S:z+27}
A.lrp.prototype={
$1(d){var x=null
return B.a([E.BM(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),T.ek,!1,x,new A.lrf(this.a,d))],y.p)},
$S:199}
A.lrf.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lsa.prototype={
$0(){return A.lvK(this.a)},
$S:10}
A.lwg.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cJP(B.a([E.Sq(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lvT(d)),E.BM(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lvU(d))],y.p),x,v)},
$S:z+2}
A.lvT.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lvU.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lpD.prototype={
$0(){return this.blp()},
blp(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.ma3(new A.lpw(p,u,r),new A.lpm(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lpm.prototype={
$1(d){var x=this,w=x.f
return new A.aV0(x.b,x.c,x.d,x.e,new A.lp5(x.a,w),null,w.l("aV0<0>"))},
$S(){return this.f.l("aV0<0>(c)")}}
A.lp5.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lpw.prototype={
$1(d){var x=null
return B.a([E.BM(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lp6(this.a,d))],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lp6.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.luU.prototype={
$1(d){var x=this.a
new A.lsL(x,d).$0()
x.W()
return null},
$S:z+28}
A.lsL.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.luV.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.luW.prototype={
$1(d){var x=this.a
new A.lsK(x,d).$0()
x.W()
return null},
$S:8}
A.lsK.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.luX.prototype={
$1(d){return d.c},
$S:z+29}
A.luZ.prototype={
$1(d){var x=this.a
new A.lsJ(x,d).$0()
x.W()
return null},
$S:z+30}
A.lsJ.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lv_.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:z+31}
A.lv0.prototype={
$1(d){var x=this.a
new A.lsI(x,d).$0()
x.W()
return null},
$S:8}
A.lsI.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.lvB.prototype={
$1(d){var x,w=this.a.c
w.toString
x=this.b
return E.nyC(w,new B.cG(d,!x,!1,!1,x,C.aO))},
$S:1542}
A.lv1.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:49}
A.jFm.prototype={
$1(d){var x=this.a
x.n(new A.jFd(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jFd.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iMg.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qK(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nyw(!0,u,p.v(0,"start"),m,u,o,l,q.gpB(),n)
l=r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.q.cs(o,60)
o=C.q.a5(o,60)
o=E.naH(!0,p.v(0,"end"),l,new A.iLO(t),u,new R.ew(m,o,0))
m=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.K)
for(x=y.z,w=0;w<3;++w){v=G.bh[w]
l.push(new E.BN(v.a,D.aW(v.b,s),x))}s=E.fux(l,m,new A.iLP(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,o,s,E.Oe(C.ap,!1,u,!0,p.v(0,"note"),u,u,m,u,u,q,u,5,2,!1,new A.iLQ(t),u,u,u,!1,u,u,u,u,u)],y.p),C.k,u,C.b,C.f,16,C.c)},
$S:87}
A.iLO.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gc_()
new A.iLj(x,d).$0()
w.W()}},
$S:z+7}
A.iLj.prototype={
$0(){var x=this.b
return this.a.gc_().c=x.a*60+x.b},
$S:0}
A.iLP.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLi(x,d).$0()
w.W()
return null},
$S:1}
A.iLi.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iLQ.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLh(x,d).$0()
w.W()
return null},
$S:1}
A.iLh.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lMT.prototype={
$0(){return new H.a5(new A.lLQ(this.a),null)},
$S:z+6}
A.lLQ.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gR()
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
if(t.length===0)q.push(new A.lKM(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lKN(a3,t[o]))
q.push(new A.lKO(a3,t))
n=new A.VH(s,q,AN.ik)
m=a3.a.c.gnZ()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(m.length===0)q.push(new A.lKP(a3))
for(p=H.a_(m,0,y.m),l=J.O(p.a),p=p.b,k=new H.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.Z())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lKQ(j,a3))}q.push(new A.lKR(a3))
h=new A.VH(s,q,A3.nx)
g=a3.a.c.gmJ()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(g.length===0)q.push(new A.lKS(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lKT(g[o],a3))
f=new A.VH(s,q,A3.nz)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lKV(G.bT[o],a3))
e=new A.VH(s,r,A3.m8)
s=a3.a.c.jw(G.iQ)
d=O.lm(new A.lKW(a3,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.lMh()
a0=new H.co(A.oBY(a3),a3.w)
a1=new H.co(A.oCj(a3),a3.y)
r=a3.a.c.b.b
q=$.dl()
p=new D.e(r).gcr()[B.b5(q)-1]
l=r===G.ao?"\u060c ":" \xb7 "
q=new D.e(r).hH(q)
r=a3.c
r.toString
r=E.d9(r)
if(r==null)r=$.d3()
k=a3.c
k.toString
k=E.d9(k)
if(k==null)k=$.d3()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.x.u(k.a.w),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.d9(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.d3():q).b.b,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([X.lT(a2,B.a([new X.fu(a2,a2,B.a([a0,C.an,a1],p))],y.S),A2.nX,U.dC,U.fD),A.oBd(a3,n,e,t.length!==0),F.C(B.a([F.R(s.$1(B.a([h,f],p)),1),F.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.iy(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:9}
A.lKM.prototype={
$0(){var x=null
return E.xD(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:42}
A.lKN.prototype={
$0(){return A.oBC(this.a,this.b)},
$S:42}
A.lKO.prototype={
$0(){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).nY(new B.aU(t,new A.lJP(),B.aM(t).l("aU<1>")).gaf(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.xD(I.fnw,new A.lJQ(w),!1,v,u,x)},
$S:z+1}
A.lJP.prototype={
$1(d){return d.y},
$S:z+4}
A.lJQ.prototype={
$0(){return this.a.bv(G.d7)},
$S:0}
A.lKP.prototype={
$0(){var x=null
return E.xD(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:42}
A.lKQ.prototype={
$0(){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.xD(new A.Hl(new A.bm_(w,t),new H.aw("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nM(q)+A.ngN(s)+s.a.c.c4(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:42}
A.lKR.prototype={
$0(){var x=null,w=this.a
return E.xD(I.fnH,new A.lJO(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+1}
A.lJO.prototype={
$0(){return this.a.bv(G.f9)},
$S:0}
A.lKS.prototype={
$0(){var x=null
return E.xD(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:42}
A.lKT.prototype={
$0(){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.xD(new A.Hl(Ah.C8,new H.aw("today-later-lead-"+w.a,y.O)),new A.lJN(v,w),!1,B.d(new D.e(u).gcr()[B.b5(w.f)-1]+A.ngN(v)+v.a.c.c4(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+1}
A.lJN.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lKV.prototype={
$0(){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.xD(new A.aSU(x,new H.aw("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+1}
A.lKW.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=B.a([],y.T)
if(J.fh(r.a.c.z.a[0]))p.push(new A.lJL(r))
for(x=H.a_(r.a.c.z.a[0],0,y.n),w=J.O(x.a),x=x.b,v=new H.a0(w,x),u=this.b;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.Z())
t.a=t.b=null
t.b=s.a
t.a=s.b
p.push(new A.lJM(t,r,u,e))}return new A.VH(q,p,B9.pL)},
$S:z+33}
A.lJL.prototype={
$0(){var x=null
return E.xD(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:42}
A.lJM.prototype={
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
p=B.d(new D.e(v.b.b).l3(q,v.cW(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oR(s,q)
return E.xD(new A.Hl(x,new H.aw("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.jF(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+1}
A.lMh.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lE1.prototype={
$3$level(d,e,f){var x=f?U.fD:U.m5
return X.lT(null,B.a([new X.fu(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nX,U.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:174}
A.lFX.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+4}
A.lGs.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.ewE(new A.lH3(r,t,v.c,v.d),s,!1,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lH3.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.Sq(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.lGR(d))],y.p),i=o.c,h=C.i.G(i,1,1.6)
i=i>1.4?3:5
x=k.a.c.b.b
w=new D.e(x).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new E.O9(D.aW(q.b,p.b.b),new A.lGS(d,q),B.a([p.c4(q.d)],s),n,n))}return E.cJP(j,B.J(n,n,n,new B.t(new B.D(0,1/0,0,52*h*i+56),E.nyu(!0,v,x,w,n),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+2}
A.lGR.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lGS.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lFt.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).oa(s)
u=new D.e(u.a.c.b.b).oJ(x)
t=w.e
t=w.d?t.r:t.w
return new B.hf(B.J(v,v,v,AC.cJ(C.F,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.Q.v6(t,Z.a5,44,1.1),v,C.U,v,v,v),AD.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lFY.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lFZ.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.BM(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Am.G1,!1,A9.hG,s.gop())
s=u.b.length===0
x=s?t:u.c
w=E.kO(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),W.FY,!1,A9.i_,x)
if(u.d)v=A8.tq(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.BM(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),W.FX,!1,t,s)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lIM.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj6().length)
t=new D.e(o.a.c.b.b).aW(this.b)
v=o.a.c.b.b
s=new A.cgI(new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lIC(o),Ac.w3)
r=new A.cgI(new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lID(o),Ac.w4)
q=new A.eo7(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new AA.e8(F.C(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lIC.prototype={
$0(){return this.a.bv(G.d7)},
$S:0}
A.lID.prototype={
$0(){return this.a.bv(G.f9)},
$S:0}
A.lEm.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.jMa.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.kso.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=E.d9(d)
if(p==null)p=$.d3()
x=y.p
w=B.a([],x)
for(v=H.a_(this.a.d,0,y.cq),u=J.O(v.a),v=v.b,t=new H.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.Z())
r=B.a([],x)
if(s.a>0)r.push(I.cCC)
r.push(s.b.$0())
C.d.D(w,r)}return E.fX(q,!1,new B.n(AL.cR,B.h(w,C.k,q,C.b,C.f,0,C.c),q),q,K.mU,q,p.r,!1,C.n,q)},
$S:z+34}
A.lTL.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iws.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.c
if(u<=0)v=B7.oe
else{v=v.d?A1.fM:C.n
x=e.d
v=E.fX(w,!1,new B.u(14,C.i.G(x*u,14,x),w,w),w,K.C4,w,7,!1,v,w)}return E.fX(w,!1,new B.a7(Ar.be,w,w,v,w),w,K.r4,w,7,!1,C.n,w)},
$S:z+35}
A.lZJ.prototype={
$1(d){return new E.a4r(d,null)},
$S:z+37}
A.lZo.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cJP(B.a([E.Sq(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lYO(d)),E.kO(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lYP(d)),E.BM(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lYQ(d))],y.p),u,v)},
$S:z+2}
A.lYO.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lYP.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lYQ.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_m.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lY_.prototype={
$2(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Settings",e="Add entry",d="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",a0="\u8a18\u9332\u3092\u8ffd\u52a0",a1="Eintrag hinzuf\xfcgen",a2="maya",a3="Fieldwork Studio",a4=this.a,a5=a4.a.c
if(!a5.f){a5=a5.b.b
x=B.d(new D.e(a5).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
return new A.Hx(E.a4q(B.a([E.BM(!1,B.d(new D.e(a5).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,!1,g,new A.lXm(a4))],y.p),I.dDO,g,x,K.tu),g,g,!0,1136,g)}a5=B.a2(a6,C.ab,y.w).w.a.a
if(a5<600)a5=N.bl
else a5=a5<1024?N.cw:N.bM
w=a5===N.bl
a5=B.a([],y._)
for(x=H.a_(B.a([new B.v(a4.w,N.aG),new B.v(a4.x,N.bp),new B.v(a4.y,N.bp),new B.v(a4.z,N.aG)],y.U),0,y.b),v=J.O(x.a),x=x.b,u=new H.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=a4.a.c.b.b
a5.push(new E.a4s(r.a,new B.N(new D.e(t).gkh()[s].a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),new B.N(new D.e(t).gkh()[s].b,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),r.b))}x=a4.a.c
v=x.CW
u=B.a([],y.a)
for(q=0;q<4;++q){p=G.bJ[q]
t=p.a
o=A4.rq[t]
A:{if(G.f9===p&&w){t=new D.e(a4.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(G.o4===p&&w){t=new D.e(a4.a.c.b.b).j(f,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}n=new D.e(a4.a.c.b.b)
t=[n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j(f,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t]
break A}u.push(new E.Ik(new B.c4(o,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}t=a4.a.c
o=t.r
n=t.as==null
if(w)m=!n||o===G.f9||o===G.o4
else m=!1
if(m)m=g
else{m=t.b.b
l=new D.e(m).j(e,d,a0,a1)
m=new D.e(m).j(e,d,a0,a1)
l=E.YS(E.nyA(T.ek,A.lrP(a4),m),l)
m=l}l=A.lrP(a4)
k=t.b.b
l=E.BM(!1,B.d(new D.e(k).j(e,d,a0,a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),T.ek,!1,g,l)
k=new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
t=t.cW(a2)
j=a4.a.c.cW(a2)
i=B.d(a4.a.c.cW(a2),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=a4.a.c
t=B.J(g,!0,g,E.xD(new A.aSU(j,g),new A.lXn(a4),!1,B.d(new D.e(h.b.b).j(a3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),i,g),!1,g,g,g,g,g,!0,g,!1,g,g,g,g,g,g,g,g,g,g,g,g,g,k+", "+t,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.o,g)
switch(h.r.a){case 0:k=A.oCA(a4)
break
case 1:k=A.oz0(a4)
break
case 2:k=A.ozY(a4)
break
case 3:k=A.ozK(a4)
break
default:k=g}return E.nz0(new E.b4o(u,o.a,new A.lXo(a4),k,g,!1,I.fq6,m,l,t,n,g),x.gpE(),v,a5)},
$S:11}
A.lXm.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(G.bj)
return null},
$S:0}
A.lXo.prototype={
$1(d){return this.a.bv(G.bJ[d])},
$S:2}
A.lXn.prototype={
$0(){return this.a.bv(G.o4)},
$S:0}
A.krg.prototype={
$1(d){var x=null
return new B.a7(C.aU,x,x,new B.t(new B.D(0,this.a.a.r,0,1/0),d,x),x)},
$S:25}
A.kNg.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw(),u=v.b,t=E.nmv(u.r,u.f,C.af),s=E.nmv(u.r,u.f,C.I),r=x
switch(u.a.a){case 0:break
case 1:r=C.af
break
case 2:r=C.I
break}return E.nyn(r,new A.kNf(w,u),s,!1,new A.clg(v,w.e),new B.lN(u.b.b,x,x),x,L.i8,t,"Stint")},
$S:z+38}
A.kNf.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oE(!0,q)
r=this.a
x=B.az(y.u,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kNd(r))}e.toString
return new O.ho(s,B.hy(Bc.Dn(new AH.hw(x,e,t),new A.kNe(r)),q),t)},
$S:z+25}
A.kNe.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kNd.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a._instance_1u
x(A.c_d.prototype,"giv","cd",9)
var v
w(v=A.cbq.prototype,"gb8","b1",3)
w(v,"gaE","aU",3)
w(v,"gbe","aT",3)
w(v,"gbb","aZ",3)
x(v=A.br4.prototype,"gi9","hl",8)
x(v,"gip","eb",9)
x(v,"gkT","i5",8)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.k,[A.bZH,A.aV0,A.aTH,A.Hx,A.bQC,A.clg])
v(B.m,[A.c_d,A.c8e,A.c_s,A.br4,A.e3F,A.edc])
v(B.dV,[A.iDx,A.iDz,A.iJv,A.iIS,A.iFq,A.iFp,A.k8p,A.k8u,A.k8s,A.lkh,A.lk2,A.lja,A.liD,A.lgN,A.lhI,A.l7O,A.l7K,A.l90,A.lbB,A.lba,A.m2K,A.lwB,A.lqs,A.lv_,A.lv1,A.iMg,A.lLQ,A.lKW,A.lFY,A.lFZ,A.lIM,A.lTL,A.iws,A.lY_,A.kNg,A.kNf])
v(B.d6,[A.iE8,A.iE9,A.iFf,A.iFg,A.iFh,A.iEJ,A.iEK,A.iFj,A.iFk,A.iFl,A.iFm,A.iFn,A.iFo,A.igx,A.keN,A.k8t,A.k8r,A.k8q,A.lkH,A.lkG,A.lkw,A.lje,A.ljd,A.ljb,A.ljc,A.lfr,A.lgS,A.lhB,A.lg9,A.lg8,A.lg7,A.lg6,A.l78,A.l79,A.leB,A.lc2,A.las,A.lat,A.lau,A.law,A.lc1,A.lbb,A.maG,A.maF,A.maH,A.maa,A.m39,A.lwU,A.lpN,A.lpM,A.lrq,A.lrp,A.lwg,A.lpm,A.lp5,A.lpw,A.luU,A.luV,A.luW,A.luX,A.luZ,A.lv0,A.lvB,A.jFm,A.iLO,A.iLP,A.iLQ,A.lJP,A.lMh,A.lE1,A.lFX,A.lH3,A.lFt,A.jMa,A.kso,A.lZJ,A.lZo,A.lXo,A.krg])
v(B.i,[A.aUK,A.dly,A.Hl,A.bm_,A.c4o,A.cgI,A.VH,A.eo7,A.dqY,A.edl,A.aSU])
u(A.dwK,B.di)
u(A.UY,B.dN)
u(A.esd,B.I)
u(A.ese,A.esd)
u(A.cbq,A.ese)
v(B.dR,[A.ldY,A.lhC,A.lhD,A.lhF,A.lhG,A.lhH,A.l8k,A.l8l,A.l80,A.l8m,A.l7a,A.l6X,A.l7b,A.l7c,A.lfc,A.lf0,A.ler,A.leC,A.ldE,A.l9J,A.l9I,A.l9H,A.l9G,A.lbC,A.lbD,A.mab,A.lwV,A.lqr,A.lqt,A.ls0,A.lrf,A.lsa,A.lvT,A.lvU,A.lpD,A.lp6,A.lsL,A.lsK,A.lsJ,A.lsI,A.jFd,A.iLj,A.iLi,A.iLh,A.lMT,A.lKM,A.lKN,A.lKO,A.lJQ,A.lKP,A.lKQ,A.lKR,A.lJO,A.lKS,A.lKT,A.lJN,A.lKV,A.lJL,A.lJM,A.lGs,A.lGR,A.lGS,A.lIC,A.lID,A.lEm,A.lYO,A.lYP,A.lYQ,A.m_m,A.lXm,A.lXn,A.kNe,A.kNd])
u(A.dHw,B.bb)
u(A.dY0,B.jT)
x(A.esd,B.ay)
w(A.ese,B.bj)})()
B.cy(b.typeUniverse,JSON.parse('{"bZH":{"k":[],"b":[]},"UY":{"dN":["I"],"e9":[],"fc":["I"],"eU":[]},"aV0":{"k":[],"b":[]},"aTH":{"k":[],"b":[]},"c_s":{"m":["aTH"]},"VH":{"i":[],"b":[]},"br4":{"m":["clg"]},"Hx":{"k":[],"b":[]},"bQC":{"k":[],"b":[]},"clg":{"k":[],"b":[]},"c_d":{"m":["bZH"]},"aUK":{"i":[],"b":[]},"dly":{"i":[],"b":[]},"dwK":{"di":[],"aV":[],"b":[]},"cbq":{"bj":["I","UY"],"I":[],"ay":["I","UY"],"P":[],"aY":[],"ay.1":"UY","bj.1":"UY","bj.0":"I","ay.0":"I"},"c8e":{"m":["aV0<1>"]},"Hl":{"i":[],"b":[]},"bm_":{"i":[],"b":[]},"dHw":{"bb":[],"aV":[],"b":[]},"dY0":{"I":[],"bJ":["I"],"P":[],"aY":[]},"c4o":{"i":[],"b":[]},"cgI":{"i":[],"b":[]},"eo7":{"i":[],"b":[]},"dqY":{"i":[],"b":[]},"e3F":{"m":["Hx"]},"edl":{"i":[],"b":[]},"aSU":{"i":[],"b":[]},"edc":{"m":["bQC"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),g:x("D"),k:x("aX"),I:x("e2"),z:x("BN<l>"),V:x("BN<ek>"),Y:x("BN<el>"),W:x("Il<en>"),d:x("o<f>"),P:x("o<a4k>"),e:x("o<O9>"),a:x("o<Ik>"),q:x("o<atY>"),K:x("o<BN<l>>"),Q:x("o<BN<ek>>"),Z:x("o<BN<el>>"),o:x("o<Ss>"),i:x("o<Il<en>>"),_:x("o<a4s>"),R:x("o<fM>"),r:x("o<cV>"),C:x("o<ej>"),U:x("o<+(dM<m<k>>,jv)>"),f:x("o<+(r,r)>"),F:x("o<j9>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),c:x("o<r?>"),T:x("o<b()>"),j:x("al<fk>"),D:x("al<m<k>>"),E:x("al<c_s>"),t:x("al<br4>"),w:x("eT"),J:x("en"),b:x("+(dM<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),m:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),x:x("I"),u:x("h_"),G:x("ef"),N:x("l"),B:x("ek"),A:x("el"),v:x("lE<l>"),O:x("aw<l>"),l:x("b"),cq:x("b()"),L:x("UY"),y:x("A"),cb:x("r"),bL:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.cCB=new E.atV(C.x,1,0,0,null)
I.aAG=new E.atV(C.y,1,0,0,null)
I.cCC=new E.atV(C.y,1,12,12,null)
I.cCS=new E.atZ(null,56,10,null)
I.dCP=new B.c4(W.FU,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dvj=new B.j(57677,"Lucide","lucide_icons_flutter",!1)
I.dCX=new B.c4(I.dvj,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dDb=new B.c4(Ak.FV,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dDm=new B.c4(B3.v3,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dgo=new B.j(57614,"Lucide","lucide_icons_flutter",!1)
I.dDO=new B.c4(I.dgo,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.eVb=new B.u(null,96,null,null)
I.eX0=new Ad.ob(I.eVb,null)
I.fni=new A.c4o(!0,10,AK.kQ)
I.fno=new A.Hl(Aw.x8,null)
I.fnw=new A.Hl(Af.v6,AO.oS)
I.fnH=new A.Hl(Ag.rb,null)
I.fq6=new A.edl(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pfx","oak",()=>{var w,v,u,t,s=B.a([],B.L("o<dX>"))
for(w=K.aRN.giC(),w=w.gaO(w);w.B();){v=w.gF()
u=v.a
t=v.b.a[0]
v=A.o2m(E.nl9(u,C.af))
s.push(B5.aBy(A.o2m(E.nl9(u,C.I)),u,t,v))}return s})
x($,"pgg","oaJ",()=>$.oak())
x($,"pdF","o93",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.oaJ(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["eprB5Rwz9tRrIZUhxryRDpMryKk="]=a.current})($__dart_deferred_initializers__);