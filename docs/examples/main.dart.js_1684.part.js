((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Am,An,Ao,Ap,Aq,H,Ar,As,At,A7,Au,V,Av,Aw,Ax,Ay,Z,A_,A8,A0,T,A9,Aa,Az,AA,AB,R,AC,A={
of_(d){var x,w,v,u,t=null,s=Q.wG(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).aP(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aP(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.e_
break A}u=N.f3
break A}s=A.fAZ(v,w?t:new D.e(d.a.c.b.b).i("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,t,u,s)
x=d.a.c.b.b
v=new D.e(x).i("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aP(p)
return B.a([s,A.fAZ(t,t,new D.e(d.a.c.b.b).qA(o),v,t,t,x)],y.o)},
oZg(d){var x,w,v,u=null,t=d.a.c.glz().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).i("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pS(x.gq8(),t)
x=A.fAZ(u,u,new D.e(d.a.c.b.b).i("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,u,x)
break A}return x},
oee(d,e,f){var x=null
return new A.dAi(B.a([E.bIM(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.fyh(new B.a7(C.aV,x,x,f,x),x)],y.p),x)},
oeV(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wE(d.a.c),t=d.a.c,s=t.b.b
return A.oee(d,new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.bIA(u.c,u.a,u.b,new D.e(s).i(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).glt(),Q.wF(t),null))},
oel(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Estimate and actual time",k="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",j="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",i="Gesch\xe4tzte und tats\xe4chliche Zeit",h=new D.e(a1.a.c.b.b).i(l,k,j,i),g=y.p,f=B.a([],g),e=a1.a.c.glz().length,d=a1.a,a0=a1.c
if(e===0){g=new D.e(d.c.b.b).i("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
a0.toString
a0=E.d9(a0)
f.push(B.d(g,m,m,m,m,m,m,m,m,m,(a0==null?$.d6():a0).b.w,m,m,m,m,m))}else{e=new D.e(d.c.b.b).i("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
a0.toString
a0=E.d9(a0)
e=B.d(e,m,m,m,m,m,m,m,m,m,(a0==null?$.d6():a0).b.w,m,m,m,m,m)
d=new D.e(a1.a.c.b.b).i(l,k,j,i)
a0=B.a([],y.q)
for(x=Q.wC(a1.a.c),w=x.length,v=y.f,u=0;u<x.length;x.length===w||(0,B.F)(x),++u){t=x[u]
s=B.a([],v)
for(r=t.b,q=r.length,p=0;p<r.length;r.length===q||(0,B.F)(r),++p){o=r[p]
n=o.b
if(n!=null)s.push(new B.v(o.a/60,n/60))}a0.push(new E.awK(t.a,s))}x=a1.a.c
w=new D.e(x.b.b).gnu()
C.d.D(f,B.a([e,E.o_y(new A.ks3(a1),a2,d,Q.wD(x),a0,w)],g))}return A.oee(a1,h,B.h(f,C.k,m,C.b,C.j,12,C.c))},
p2y(d){var x=null
return B_.w5(B.J(x,x,x,B.ug(C.m,x,d.f,C.e7,B.va(),new A.lFU(d),x,x,C.jn,!1,x,C.jx),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lFV(d),y.H)},
ogS(d){return new A.lys(d)},
ohl(d){var x
d.e.fP(L.dv)
x=d.a.c
new A.lA6().$1(x.c)
x.V()},
lqp(d){var x=0,w=B.ah(y.H)
var $async$lqp=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=2
return B.a9(d.bO(),$async$lqp)
case 2:if(f&&d.c!=null)d.a.c.po()
return B.af(null,w)}})
return B.ag($async$lqp,w)},
p1r(d){return new A.lxY(d)},
p1N(d){return new A.lyB(d)},
lAw(d,e){var x=0,w=B.ah(y.H),v,u
var $async$lAw=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:x=e===F.dD&&d.a.c.ax!=null?3:4
break
case 3:x=5
return B.a9(d.bO(),$async$lAw)
case 5:if(!g||d.c==null){x=1
break}d.a.c.cY(null)
case 4:u=d.a.c
u.y=e
u.V()
case 1:return B.af(v,w)}})
return B.ag($async$lAw,w)},
ohu(d,e,f){var x=null,w=B.a([B.bO(0,A.p0x(d,f,e),0,0,0)],y.p),v=d.a.c
if(!v.e){v=new D.e(v.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe")
w.push(new B.dg(x,x,16,16,x,x,E.nAy(R.e4,A.p1r(d),v),x))}return new B.ac(C.M,x,C.a_,C.m,w,x)},
p0x(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=null,m=d.a.c,l=m.c,k=m.gj6(),j=J.hq(d.a.c.as.a[6])&&l.gnB()
m=d.a.c
x=m.b.b
w=B.d(new D.e(x).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
x=new D.e(x).i("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b7G(B.a([E.a_E(E.y5(B.aS(AV.qp,n,n,n,n,n,n,n,n,n,n,n,n,n),m.ge0(),!1,n,x),x),d.giP()],v),n,w)
t=new A.loh()
w=d.a.c.b.b
x=new D.e(w).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(n,n,n,E.o_A(d.e,new D.e(w).i("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),n,new A.loj(d)),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,x,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n)
w=A.p19(d,e)
m=d.a.c
s=m.e
r=B.aS(s?A0.ee:Aw.tP,n,n,n,n,n,n,n,n,n,n,n,n,n)
m=m.b.b
m=B.a([x,Ad.tT(w,n,n,8,E.kN(B.d(s?new D.e(m).i("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(m).i("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),r,!1,n,new A.lok(d)),8)],v)
if(e){x=new D.e(d.a.c.b.b).i("View","\u0637\u0631\u064a\u0642\u0629 \u0627\u0644\u0639\u0631\u0636","\u8868\u793a","Ansicht")
w=B.a([],y.b)
for(s=y.U,q=0;q<2;++q){p=M.jk[q]
r=new D.e(d.a.c.b.b)
w.push(new E.DO(p,[r.i("List","\u0642\u0627\u0626\u0645\u0629","\u30ea\u30b9\u30c8","Liste"),r.i("Table","\u062c\u062f\u0648\u0644","\u8868","Tabelle")][p.a],n,s))}s=d.a.c.y
m.push(new B.a7(C.C,n,n,E.nAH(A.p1N(d),w,x,s,y.b9),n))}if(l.giJ()>0){x=B.a([],v)
w=l.a
if(w!==F.fy)x.push(t.$2(new D.e(d.a.c.b.b).tz(w),new A.lol(d)))
for(w=l.d,w=w.gaM(w);w.B();){s=w.gG()
x.push(t.$2(d.a.c.bR(s),new A.lon(d,s)))}for(w=l.e,w=w.gaM(w);w.B();){s=w.gG()
x.push(t.$2(d.a.c.bS(s),new A.loo(d,s)))}for(w=l.f,w=w.gaM(w);w.B();){s=w.gG()
r=new D.e(d.a.c.b.b)
x.push(t.$2([r.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),r.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),r.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][s.a],new A.lop(d,s)))}m.push(Af.hJ(x,L.at,C.x,8,8))}if(d.a.c.e)m.push(A.p0n(d))
x=d.a
if(j){x=x.c.b.b
w=B.d(new D.e(x).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
s=B.d(new D.e(x).i("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
r=A.ogS(d)
o=E.a6q(B.a([E.kN(B.d(new D.e(x).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),n,!1,n,r)],v),AE.aDE,s,w,n)}else{x=x.c.b.b
w=B.d(new D.e(x).i("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
o=E.a6q(C.ay,I.dEQ,B.d(new D.e(x).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),w,K.tN)}x=d.a.c
if(x.Q!==M.eb){m=B.aM(m,y.l)
m.push(d.jZ(new A.loq(o)))
return E.nAF(new A.Ik(B.h(m,C.k,n,C.b,C.j,16,C.c),u,n,!0,1136,n),x.ge0())}m=B.aM(m,y.l)
w=k.length
if(w===0)m.push(o)
else m.push(E.bIM(B.d(new D.e(d.a.c.b.b).mm(w),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),!0))
m=B.a([new A6.lB(B.h(m,C.k,n,C.b,C.j,16,C.c),n)],v)
if(f&&k.length!==0)m.push(new A6.lB(A.p2h(d),n))
else m.push(Bf.Ka(new A.lor(k,d),k.length,n))
m.push(I.f_S)
return E.nAF(new A.Ik(AJ.tv(0,n,C.m,n,C.t,n,L.ho,n,n,n,!1,n,C.w,!1,m),u,n,!1,1136,n),x.ge0())},
p0n(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.ogi(d,T.fB(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.cOi(p,B.d(new D.e(m.b.b).oQ(T.fB(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,K.aa2),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=G.bh(L.L,B.a([m,E.Ps(B.d(new D.e(x.b.b).i("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x.goP())],w),L.ax,C.x,L.L,8,8,p)
m=new D.e(d.a.c.b.b).i("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.mz(o)
q.D(0,r.d)
r=new T.lX(q,u).gag(0)===0?p:s.d
v.push(new E.Jg(K.b6O,r,new B.M(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),s.c,s.x,!1,p))}return B.h(B.a([x,E.o_K(v,new A.lnY(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
p0F(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.bZ([p],o),m=d.a.c
if(m.e)x=T.fB(m.d,o).a.k(0,p)
else{o=m.ax
x=(o==null?q:o.c.a)===p}o=d.a.c
o=o.e?new A.KD(E.nAv(q,q,C.n,x),q):new A.aW_(o.bS(e.e),q)
m=d.a.c
w=B.d(D.az(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.bR(e.d)
v=d.a.c.b.b
u=v===F.ab?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).fO(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=d.a.c
u=m.e
t=u?q:AD.a0S
s=E.vo(new B.a5(!0,o,q),new A.loV(d,e),x,v,w,t)
if(u)s=new B.cT(B.J(q,q,x,s,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=m.b.b
m=e.y?new D.e(o).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
o=B.a([new Ak.eo(m,q,new A.loW(d,n,e),!1,q),new Ak.eo(new D.e(o).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.loX(d,n),!0,q)],y.C)
r=E.o_D(d.a.c.e?s:new B.ac(C.aH,q,C.a_,C.m,B.a([s,new B.n(Aq.xg,A.p0P(d,n,p),q)],y.p),q),o)
if(!f)return r
return B.h(B.a([r,I.aBU],y.p),C.k,q,C.b,C.j,0,C.c)},
ogi(d,e){var x,w,v,u,t=null,s=e.gfd(e)&&J.mI(d.a.c.as.a[6],new A.lni(e)).cM(0,new A.lnj()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).i("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).i("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.aS(s?Av.Lw:A0.de,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new Y.cY(x,t,u,new A.lnk(d,e,s),t,t,t,t,!1,!1),new Y.cY(new D.e(w).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,I.dFq,new A.lnl(d,e),t,t,t,t,!1,!1),new Y.cY(new D.e(w).i("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,A9.Cy,new A.lnm(d,e),t,t,t,t,!0,!1)],y.r)},
p0P(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).i(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===F.ab?"\u060c ":" \xb7 "
u=new D.e(u).i(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.fzu(new A.lpN(t+s+f),A.ogi(d,e),u)},
bsS(d,e,f){var x=0,w=B.ah(y.H),v,u,t
var $async$bsS=B.ai(function(g,h){if(g===1)return B.ae(h,w)
for(;;)switch(x){case 0:u=d.a.c.ax
t=e.k(0,u==null?null:u.c.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.a9(d.bO(),$async$bsS)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.af(v,w)}})
return B.ag($async$bsS,w)},
oh9(d,e){return A.bsS(d,e,new A.lzQ(d,e))},
en2(d,e){var x=0,w=B.ah(y.H),v,u,t
var $async$en2=B.ai(function(f,g){if(f===1)return B.ae(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzB(null,new A.lze(d),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$en2)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.a9(A.bsS(d,e,new A.lzf(d,e,u)),$async$en2)
case 5:case 4:return B.af(null,w)}})
return B.ag($async$en2,w)},
p2h(d){return new B.bf(new A.lDs(d),null,d.a.c.gfD(),null)},
p19(d,e){var x=d.a.c,w=new A.lwU(x.c,d)
if(!e)return w.$1(A.p1z(d))
return E.o_r(new A.lwl(w),new A.lwm(d),new D.e(x.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),520)},
ogH(d,e,f,g){return new H.a4(new A.ltK(d,e,f,g),null)},
lul(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lul=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=d.a.c.c.mS()
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzB(new A.lvx(d,u),new A.lvy(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$lul)
case 2:return B.af(null,w)}})
return B.ag($async$lul,w)},
p1z(d){return new A.ly6(d)},
p8i(d){return new H.a4(new A.ms_(d),null)},
mzB(d,e,f,g,h,i){var x,w,v,u=null
if(B.X(g,C.a2,y.w).w.a.a<600){x=B.ay(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mAc(x,i))
if(v==null)v=C.ay
return E.ox9(new A.mAd(e),g,v,w,i)}return E.cw4(new A.mAe(d,h,e,f,i),g,!1,u,i)},
nHX(d,e,f,g,h,i){var x,w,v,u=null,t=B.a([],y.p)
for(x=g.length,w=0;w<g.length;g.length===x||(0,B.F)(g),++w){v=g[w]
t.push(new E.b7I(h.k(0,v),new A.msp(f,h,v,i),new B.M(d.$1(v),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,u,u))}return E.o_2(t,u,u,e)},
p3v(d){var x,w,v,u,t,s,r,q=null,p="Zeiterfassung",o=d.a.c,n=o.w
o=new D.e(o.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p)
x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?q:x.gS()
x=(x==null?C.y:x).Z(1)
w=y.p
v=B.a([],w)
for(u=0;u<2;++u){t=Ac.eY[u]
s=new D.e(d.a.c.b.b)
v.push(new B.M([s.i("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),s.i("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][t.a],q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q))}r=E.nAI(x>1.4,new A.lS7(d),n.a,o,v)
o=B.d(new D.e(d.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
o=E.b7G(B.a([d.giP()],w),q,o)
return new A.Ik(d.jZ(new A.lS8(r,d,n)),o,q,!0,1136,q)},
ohM(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qR(u.at)
u=d.a.c.b.b
x=new D.e(u).i("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.a_E(E.y5(B.aS(B0.rs,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lLF(d),!1,v,x),x)
w=G.R(B.J(v,v,v,new B.a5(!0,new H.a4(new A.lLG(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).i("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return G.C(B.a([x,w,E.a_E(E.y5(B.aS(B1.rr,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lLH(d),!1,v,u),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
p2T(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.d9(a5)
if(a5==null)a5=$.d6()
x=a6.c
x.toString
x=E.d9(x)
w=(x==null?$.d6():x).a
x=a6.a.c
v=x.at
u=x.mM(v)
if(u.length===0)return E.a6q(C.ay,AA.vq,a4,B.d(new D.e(a6.a.c.b.b).i("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4)
x=a6.a.c.q2(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nH(v),q=r.length,a5=a5.b.f,p=w.r,o=y.R,n=w.w,m=0;m<r.length;r.length===q||(0,B.F)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).nG(l)
j=a6.a.c
i=j.b.b
h=i===F.ab?"\u060c ":" \xb7 "
j=new D.e(i).aP(j.hx(v)[B.b9(l)-1])
j=B.a([new B.bS(h+j,a4,a4,C.a3,a4,a4,a4,a4,a4,a4,new B.aH(!0,n,a4,a4,a4,a4,a4,C.aF,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaM(u),g=new B.mm(h,new A.lL_(l));g.B();){f=h.gG().a
e=f[4]
d=a6.a.c.b.b
a0=D.az(f[3],d)
d=new D.e(d).fQ(f[5])
a1=new D.e(a6.a.c.b.b).fQ(f[1])
a2=a6.a.c
a3=a2.b.b===F.ab?"\u060c ":" \xb7 "
i.push(new E.a_z(new B.M(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.M(d+"\u2013"+a1+a3+a2.bR(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.KD(new A.bpe(e,a4),a4),new B.M(new D.e(a6.a.c.b.b).aP(f[1]-f[5]),a4,a5.cH(p,Z.a7),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,a4))}s.push(E.o_c(B.h(i,C.k,a4,C.b,C.j,0,C.c),new B.M(a4,new B.bS(k,j,a4,C.a3,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),l))}return E.nZW(s,x,Bh.dI,!0,new A.lL0(a6,v),y.k)},
p3F(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.l6(7,i)
for(x=0;x<7;++x)h[x]=B.V(B.ar(e),B.au(e),B.aG(e)+x,0,0,0,0)
w=d.a.c.hx(e)
v=y.s
u=B.a([],v)
for(i=H.a0(h,0,i),t=J.Q(i.a),i=i.b,s=new H.a1(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gG()):B.N(B.a_())
q=d.a.c.b.b
u.push(new D.e(q).gcv()[B.b9(r.b)-1]+" "+new D.e(q).aP(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
i=(i==null?C.y:i).Z(12)
t=d.a.c.b.b
s=new D.e(t).i(m,l,k,j)
t=C.d.aD(u,new D.e(t).i(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===F.ab?F.ch[B.b9(o)-1]:new D.e(u).gcv()[B.b9(o)-1])}u=new D.e(d.a.c.b.b).i(m,l,k,j)
r=B.a([],y.c)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.a6m(u,r)],y.P)
r=new D.e(d.a.c.b.b).i(m,l,k,j)
return B.J(n,n,n,new B.a5(!0,E.nZZ(180*C.i.F(i/12,1,1.6),v,r,u),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
lMh(d){var x=0,w=B.ah(y.H),v,u,t
var $async$lMh=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=new B.aq(null,y.c1)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.a9(A.mzB(new A.lMD(u,d),new A.lME(d,u),new D.e(v).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lMh)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.eBV(t,B.d(new D.e(d.a.c.b.b).i("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.af(null,w)}})
return B.ag($async$lMh,w)},
lN2(d){return new A.lNe(d)},
p32(d){return new A.lNo(d)},
lQY(d){var x=0,w=B.ah(y.H),v
var $async$lQY=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.a9(E.cw4(new A.lRu(d),v,!0,null,y.y),$async$lQY)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fh(F.bl)}return B.af(null,w)}})
return B.ag($async$lQY,w)},
nH9(d,e,f,g,h,i,j){var x=null,w=f.$1(i),v=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=f.$1(i),t=d.c
t.toString
t=E.d9(t)
return B.J(x,!0,x,E.vo(x,new A.lKR(i,d,e,h,f,g,j),!1,x,v,B.d(u,x,x,x,x,x,x,x,x,x,(t==null?$.d6():t).b.w,x,x,x,x,x)),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,w)},
p3h(a0){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Fieldwork Studio",k="Sign out",j="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",i="Abmelden",h="Weekly target",g="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",f="Wochenziel",e=a0.a.c.b,d=a0.c
d.toString
d=E.d9(d)
x=(d==null?$.d6():d).a.at
d=a0.a.c
w=new D.e(d.b.b).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
d=d.bS("maya")
v=B.d(a0.a.c.bS("maya"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=a0.a.c.b.b
v=E.vo(new A.aW_(d,m),m,!1,B.d(new D.e(u).i(l,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",l),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v,m)
d=new D.e(u).i(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i)
t=B.aS(B2.rt,m,m,x,m,m,m,m,m,m,m,m,m,m)
u=B.d(new D.e(u).i(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i),m,m,m,m,m,m,m,m,m,B.di(m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m),m,m,m,m,m)
s=y.p
r=E.awI(B.a([v,B.J(m,!0,m,E.vo(new A.KD(t,m),A.p32(a0),!1,m,u,m),!1,m,m,m,m,m,!0,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)],s),B.d(w,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
w=a0.a.c.b.b
d=new D.e(w).i("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
w=A.nH9(a0,new D.e(w).i("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(w).gDE(),new A.lQ7(e),M.iT,e.a,y.h)
u=new D.e(a0.a.c.b.b).i("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=e.d
v=t==null?0:t
q=E.awI(B.a([w,A.nH9(a0,u,new A.lQ8(a0),new A.lQ9(e),Bi.xM,v,y.cb),A.nH9(a0,new D.e(a0.a.c.b.b).i("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.lQa(),new A.lQc(e),F.ic,e.b,y.aa)],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=B.d(new D.e(d).i(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=e.e
p=E.awI(B.a([new A.dR8(B.O(E.o_b(new A.lQd(a0),60,5,new A.lQe(e),new D.e(d).i(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),1,u/60),m,m),m)],s),v)
v=new A.lQP(a0,P.eC())
u=a0.a.c.b.b
d=new D.e(u).i("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
o=E.awI(B.a([E.vo(m,m,!1,m,B.d(new D.e(u).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.fl)),E.vo(m,m,!1,m,B.d(new D.e(a0.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.cV))],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=new D.e(d).i("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
n=E.awI(B.a([E.vo(I.ftm,m,!1,m,B.d(new D.e(d).i("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),m,m,8,m,m,m,m,m,m,m,m,m,m,m,m),m)],s),B.d(v,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
v=B.d(new D.e(a0.a.c.b.b).i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
return new A.Ik(new H.a4(new A.lQf(r,p,n,q,o,a0),m),E.b7G(B.a([a0.giP()],s),m,v),m,!0,1136,m)},
nHk(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.y:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===F.ab?"\u060c ":" \xb7 "
return x},
p68(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b7G(B.a([E.a_E(E.y5(B.aS(AR.oI,x,x,x,x,x,x,x,x,x,x,x,x,x),d.giy(),!1,x,w),w),new H.cm(d.giP(),d.z)],y.p),x,v)
return new A.Ik(d.jZ(new A.m8a(d)),v,x,!0,1136,x)},
p4M(d,e,f,g){var x=null,w=new A.lZj(),v=y.p,u=B.a([w.$2(E.bIM(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.bIM(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1))],v),t=d.x
if(g)u.push(new W.fY(B.a([B.fJ(e.rE(),t,x,x),f.rE()],v),0,24,x))
else u.push(w.$3$level(B.fJ(e.rE(),t,x,x),f.rE(),!1))
return B.h(u,C.k,x,C.b,C.j,0,C.c)},
p5w(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.as.a[7],i=k.jx("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gjg()
v=B.aN(w).l("aX<1>")
u=B.aM(new B.aX(w,new A.m0w(j),v),v.l("ba.E"))
w=d.c
w.toString
w=E.d9(w)
t=(w==null?$.d6():w).a
w=d.c
w.toString
w=E.d9(w)
s=(w==null?$.d6():w).b
r=B.hX(d.a.c.as.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.y:w).Z(1)
w=new A.m_W(d,j,s,x,t)
v=d.c
v.toString
v=B.S(v,C.z)
v=v==null?l:v.gS()
if(v==null)v=C.y
p=s.x
o=p.r
o.toString
o=v.Z(o)
v=C.i.F(q,1,1.35)
n=d.a
n=x?new D.e(n.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).i("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=y.p
p=G.C(B.a([new A.dLd(o*0.3,new A.c9_(x,10*v,AM.nO),l),new G.at(1,C.R,B.d(n,AN.mv,l,l,l,l,l,l,l,l,p.u(x?t.r:t.w),l,l,l,l,l),l)],m),C.ds,l,C.b,C.j,8,C.aO,l)
v=d.a
if(x){v=v.c.b.b
v=D.az(i.b,v)}else v=new D.e(v.c.b.b).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
o=x?t.r:t.w
o=B.a([p,B.d(v,M.jy,l,l,l,l,l,l,l,l,s.e.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.bR(i.d)+A.nHk(d)+new D.e(d.a.c.b.b).oR(j.a),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===F.lw&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).ln(r,v.bS(r.a[3])),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).i("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}if(x){v=d.a.c.hZ(F.ec)
o.push(O.i_(new A.m0x(d,s),d.a.c.a.f.$0(),v,y.k))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.f.$0())
else{k=p.c.hZ(C.eW)
k=O.i_(new A.m0y(w),d.a.c.a.f.$0(),k,y.k)}return new H.a4(new A.m0A(d,u,new A.m16(x,d,q,u),x,E.fyh(B.h(B.a([v,k],m),C.k,l,C.cF,C.j,8,C.c),AL.lv)),M.ja)},
p5S(d){var x=$.ds(),w=B.V(B.ar(x),B.au(x),B.aG(x)+(1-B.b9(x)),0,0,0,0)
return new H.a4(new A.m3G(d,d.a.c.jl(w),d.a.c.hx(w)),null)},
p59(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.as.a[7]
o=o==null?q:o.b
x=e.a
w=p.bR(e.d)
v=D.az(e.b,d.a.c.b.b)
p=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.d9(t)
t=B.di(q,q,(t==null?$.d6():t).a.w,q,C.ky,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else t=q
t=B.d(v,q,q,q,q,q,q,q,q,q,t,q,q,q,q,q)
s=B.d(w,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
r=E.nAv(q,q,C.n,u)
o=o===x?B.J(q,q,q,I.ftg,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,new D.e(d.a.c.b.b).i("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q):q
return new B.cT(B.J(q,q,u,E.vo(new B.a5(!0,new A.KD(r,new H.aB("today-plan-lead-"+x,p)),q),new A.lZF(d,e),!1,s,t,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),new H.aB("plan-"+x,p))},
pci(d){var x,w=C.A.lJ(C.A.cc(d),B.f4("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.mA(new B.o9(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.mA(new B.o9(C.d.gb4(w)).gai(0))},
nmz(d){var x=0,w=B.ah(y.l),v
var $async$nmz=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(E.ov5(),$async$nmz)
case 3:v=new A.bUF(d,null)
x=1
break
case 1:return B.af(v,w)}})
return B.ag($async$nmz,w)},
c3a:function c3a(d,e,f){this.c=d
this.d=e
this.a=f},
c3K:function c3K(){var _=this
_.e=_.d=$
_.c=_.a=null},
iMD:function iMD(d){this.a=d},
iMF:function iMF(d){this.a=d},
iOH:function iOH(d){this.a=d},
iOI:function iOI(d){this.a=d},
iN5:function iN5(d,e){this.a=d
this.b=e},
iNn:function iNn(d,e){this.a=d
this.b=e},
iNp:function iNp(d,e,f){this.a=d
this.b=e
this.c=f},
iLY:function iLY(d,e){this.a=d
this.b=e},
iM_:function iM_(d,e,f){this.a=d
this.b=e
this.c=f},
iLt:function iLt(d,e){this.a=d
this.b=e},
iOd:function iOd(d,e,f){this.a=d
this.b=e
this.c=f},
iO7:function iO7(d,e){this.a=d
this.b=e},
iUq:function iUq(d,e){this.a=d
this.b=e},
iTN:function iTN(d,e,f){this.a=d
this.b=e
this.c=f},
iQc:function iQc(d){this.a=d},
iQ1:function iQ1(d){this.a=d},
iQ2:function iQ2(d,e){this.a=d
this.b=e},
iQ3:function iQ3(d,e){this.a=d
this.b=e},
iQb:function iQb(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iPn:function iPn(d,e){this.a=d
this.b=e},
iPo:function iPo(d,e){this.a=d
this.b=e},
iQ4:function iQ4(d,e){this.a=d
this.b=e},
iQ5:function iQ5(d,e){this.a=d
this.b=e},
iQ6:function iQ6(d,e){this.a=d
this.b=e},
iQ8:function iQ8(d,e){this.a=d
this.b=e},
iQ9:function iQ9(d,e){this.a=d
this.b=e},
iQa:function iQa(d){this.a=d},
dR8:function dR8(d,e){this.c=d
this.a=e},
aZG:function aZG(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
es9:function es9(){this.d=$
this.c=this.a=null},
mfj:function mfj(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
meE:function meE(d){this.a=d},
meF:function meF(d,e,f){this.a=d
this.b=e
this.c=f},
meG:function meG(d,e){this.a=d
this.b=e},
meH:function meH(d){this.a=d},
meI:function meI(d){this.a=d},
ks3:function ks3(d){this.a=d},
dAi:function dAi(d,e){this.c=d
this.a=e},
WM:function WM(d,e,f){this.du$=d
this.ad$=e
this.a=f},
cg5:function cg5(d,e,f,g,h){var _=this
_.cs$=d
_.a_$=e
_.bb$=f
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
klr:function klr(d){this.a=d},
klw:function klw(d){this.a=d},
klu:function klu(d){this.a=d},
klv:function klv(d){this.a=d},
klt:function klt(d){this.a=d},
kls:function kls(d){this.a=d},
lFV:function lFV(d){this.a=d},
lFU:function lFU(d){this.a=d},
lFK:function lFK(d){this.a=d},
lFv:function lFv(d){this.a=d},
lFg:function lFg(d){this.a=d},
lEq:function lEq(d){this.a=d},
lEp:function lEp(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lEn:function lEn(){},
lEm:function lEm(d,e){this.a=d
this.b=e},
lDP:function lDP(d,e){this.a=d
this.b=e},
lEo:function lEo(d){this.a=d},
lys:function lys(d){this.a=d},
lA6:function lA6(){},
lxY:function lxY(d){this.a=d},
lyB:function lyB(d){this.a=d},
loh:function loh(){},
loi:function loi(d){this.a=d},
loj:function loj(d){this.a=d},
loc:function loc(d){this.a=d},
lok:function lok(d){this.a=d},
lol:function lol(d){this.a=d},
lob:function lob(){},
lon:function lon(d,e){this.a=d
this.b=e},
loa:function loa(d){this.a=d},
loo:function loo(d,e){this.a=d
this.b=e},
lo9:function lo9(d){this.a=d},
lop:function lop(d,e){this.a=d
this.b=e},
lo8:function lo8(d){this.a=d},
loq:function loq(d){this.a=d},
lor:function lor(d,e){this.a=d
this.b=e},
lnY:function lnY(d,e){this.a=d
this.b=e},
lnU:function lnU(d){this.a=d},
loV:function loV(d,e){this.a=d
this.b=e},
loW:function loW(d,e,f){this.a=d
this.b=e
this.c=f},
loB:function loB(d,e,f){this.a=d
this.b=e
this.c=f},
loX:function loX(d,e){this.a=d
this.b=e},
lni:function lni(d){this.a=d},
lnj:function lnj(){},
lnk:function lnk(d,e,f){this.a=d
this.b=e
this.c=f},
ln6:function ln6(d,e,f){this.a=d
this.b=e
this.c=f},
lnl:function lnl(d,e){this.a=d
this.b=e},
lnm:function lnm(d,e){this.a=d
this.b=e},
lpN:function lpN(d){this.a=d},
lzQ:function lzQ(d,e){this.a=d
this.b=e},
lzE:function lzE(d,e){this.a=d
this.b=e},
lze:function lze(d){this.a=d},
lz5:function lz5(d,e){this.a=d
this.b=e},
lzf:function lzf(d,e,f){this.a=d
this.b=e
this.c=f},
lDs:function lDs(d){this.a=d},
lDj:function lDj(d){this.a=d},
lwU:function lwU(d,e){this.a=d
this.b=e},
lwl:function lwl(d){this.a=d},
lwm:function lwm(d){this.a=d},
lwb:function lwb(d){this.a=d},
ltK:function ltK(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lsz:function lsz(d){this.a=d},
lqW:function lqW(d){this.a=d},
lsA:function lsA(d){this.a=d},
lqV:function lqV(d){this.a=d},
lsB:function lsB(d){this.a=d},
lqU:function lqU(d){this.a=d},
lsC:function lsC(d){this.a=d},
lqT:function lqT(d){this.a=d},
lsD:function lsD(d){this.a=d},
lqR:function lqR(d){this.a=d},
lsE:function lsE(d){this.a=d},
lqQ:function lqQ(d){this.a=d},
lsF:function lsF(d){this.a=d},
lqP:function lqP(d){this.a=d},
ly6:function ly6(d){this.a=d},
lvy:function lvy(d,e){this.a=d
this.b=e},
lv6:function lv6(d,e){this.a=d
this.b=e},
luF:function luF(d,e){this.a=d
this.b=e},
luw:function luw(d,e){this.a=d
this.b=e},
lvx:function lvx(d,e){this.a=d
this.b=e},
lv7:function lv7(d,e){this.a=d
this.b=e},
lv8:function lv8(d,e,f){this.a=d
this.b=e
this.c=f},
luG:function luG(d){this.a=d},
ms_:function ms_(d){this.a=d},
mAd:function mAd(d){this.a=d},
mAc:function mAc(d,e){this.a=d
this.b=e},
mAe:function mAe(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mzI:function mzI(d,e){this.a=d
this.b=e},
mzJ:function mzJ(d){this.a=d},
msp:function msp(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lS7:function lS7(d){this.a=d},
lS8:function lS8(d,e,f){this.a=d
this.b=e
this.c=f},
lRP:function lRP(d,e,f){this.a=d
this.b=e
this.c=f},
lLF:function lLF(d){this.a=d},
lLG:function lLG(d,e){this.a=d
this.b=e},
lLH:function lLH(d){this.a=d},
lL0:function lL0(d,e){this.a=d
this.b=e},
lL_:function lL_(d){this.a=d},
lNe:function lNe(d){this.a=d},
lME:function lME(d,e){this.a=d
this.b=e},
lMD:function lMD(d,e){this.a=d
this.b=e},
lMt:function lMt(d,e){this.a=d
this.b=e},
lNo:function lNo(d){this.a=d},
lRu:function lRu(d){this.a=d},
lR6:function lR6(d){this.a=d},
lR7:function lR7(d){this.a=d},
lKR:function lKR(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lKA:function lKA(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lKj:function lKj(d,e){this.a=d
this.b=e},
lKK:function lKK(d,e,f){this.a=d
this.b=e
this.c=f},
lKk:function lKk(d,e){this.a=d
this.b=e},
lQ7:function lQ7(d){this.a=d},
lNZ:function lNZ(d,e){this.a=d
this.b=e},
lQ8:function lQ8(d){this.a=d},
lQ9:function lQ9(d){this.a=d},
lNY:function lNY(d,e){this.a=d
this.b=e},
lQa:function lQa(){},
lQc:function lQc(d){this.a=d},
lNX:function lNX(d,e){this.a=d
this.b=e},
lQd:function lQd(d){this.a=d},
lQe:function lQe(d){this.a=d},
lNW:function lNW(d,e){this.a=d
this.b=e},
lQP:function lQP(d,e){this.a=d
this.b=e},
lQf:function lQf(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aY4:function aY4(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
ccS:function ccS(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jRs:function jRs(d){this.a=d},
jRj:function jRj(d,e){this.a=d
this.b=e},
aWM:function aWM(d,e){this.c=d
this.a=e},
c3Z:function c3Z(){this.d=$
this.c=this.a=null},
iXn:function iXn(d){this.a=d},
iWV:function iWV(d){this.a=d},
iWq:function iWq(d,e){this.a=d
this.b=e},
iWW:function iWW(d){this.a=d},
iWp:function iWp(d,e){this.a=d
this.b=e},
iWX:function iWX(d){this.a=d},
iWo:function iWo(d,e){this.a=d
this.b=e},
m8a:function m8a(d){this.a=d},
m76:function m76(d){this.a=d},
m63:function m63(d,e){this.a=d
this.b=e},
m4T:function m4T(d){this.a=d},
m4S:function m4S(d){this.a=d},
m64:function m64(d,e){this.a=d
this.b=e},
m4Q:function m4Q(){},
m4R:function m4R(d){this.a=d},
m65:function m65(d){this.a=d},
m66:function m66(d,e){this.a=d
this.b=e},
m68:function m68(d){this.a=d},
m4P:function m4P(d){this.a=d},
m69:function m69(d){this.a=d},
m6a:function m6a(d,e){this.a=d
this.b=e},
m4N:function m4N(d,e){this.a=d
this.b=e},
m6b:function m6b(d,e){this.a=d
this.b=e},
m6c:function m6c(d,e){this.a=d
this.b=e},
m4L:function m4L(d){this.a=d},
m4M:function m4M(d,e,f){this.a=d
this.b=e
this.c=f},
m7z:function m7z(){},
lZj:function lZj(){},
m0w:function m0w(d){this.a=d},
m16:function m16(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m1I:function m1I(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
m1v:function m1v(d){this.a=d},
m1w:function m1w(d,e){this.a=d
this.b=e},
m_W:function m_W(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m0x:function m0x(d,e){this.a=d
this.b=e},
m0y:function m0y(d){this.a=d},
m0A:function m0A(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
m3G:function m3G(d,e,f){this.a=d
this.b=e
this.c=f},
m3w:function m3w(d){this.a=d},
m3x:function m3x(d){this.a=d},
lZF:function lZF(d,e){this.a=d
this.b=e},
KD:function KD(d,e){this.c=d
this.a=e},
bpe:function bpe(d,e){this.c=d
this.a=e},
jYi:function jYi(d){this.a=d},
dLd:function dLd(d,e,f){this.e=d
this.c=e
this.a=f},
e0Y:function e0Y(d,e,f,g){var _=this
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
c9_:function c9_(d,e,f){this.c=d
this.d=e
this.a=f},
clu:function clu(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
Xs:function Xs(d,e,f){this.c=d
this.d=e
this.a=f},
kFK:function kFK(d){this.a=d},
esZ:function esZ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
mhS:function mhS(){},
duy:function duy(d,e,f){this.c=d
this.d=e
this.a=f},
iEu:function iEu(d){this.a=d},
bul:function bul(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
mnZ:function mnZ(){},
mnE:function mnE(d){this.a=d},
mn3:function mn3(d){this.a=d},
mn4:function mn4(d){this.a=d},
mn5:function mn5(d){this.a=d},
moC:function moC(d,e){this.a=d
this.b=e},
mmf:function mmf(d){this.a=d},
mlz:function mlz(d){this.a=d},
mlB:function mlB(d){this.a=d},
mlC:function mlC(d){this.a=d},
mlA:function mlA(d){this.a=d},
Ik:function Ik(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
e7G:function e7G(d){this.d=d
this.c=this.a=null},
kEC:function kEC(d){this.a=d},
ehp:function ehp(d){this.a=d},
aW_:function aW_(d,e){this.d=d
this.a=e},
bUF:function bUF(d,e){this.c=d
this.a=e},
ehf:function ehf(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
l_E:function l_E(d){this.a=d},
l_D:function l_D(d,e){this.a=d
this.b=e},
l_C:function l_C(d){this.a=d},
l_B:function l_B(d){this.a=d},
cq2:function cq2(d,e){this.c=d
this.a=e},
ex7:function ex7(){},
ex8:function ex8(){},
fAZ(d,e,f,g,h,i,j){return new E.U9(g,j,d,i,!0,e,f,null,null,h,null)},
ow3(d){return B.a([d.e,d.f,d.c],y.d)}},I,E,K,AD,AE,Ab,D,AF,O,M,AG,A1,P,AH,F,AI,A2,AJ,Q,Ac,AK,Ad,W,AL,AM,AN,Ae,AO,S,AP,X,U,AQ,AR,AS,AT,Af,AU,Y,N,AV,AW,AX,Ag,Ah,AY,Ai,Aj,AZ,B_,B0,B1,B2,B3,B4,G,L,B5,B6,B7,B8,Ak,B9,A3,Ba,Bb,Bc,Bd,Be,A4,Al,A5,A6,Bf,Bg,Bh,Bi,Bj
J=c[1]
B=c[0]
C=c[2]
Am=c[969]
An=c[972]
Ao=c[973]
Ap=c[974]
Aq=c[517]
H=c[354]
Ar=c[301]
As=c[371]
At=c[983]
A7=c[982]
Au=c[991]
V=c[988]
Av=c[994]
Aw=c[987]
Ax=c[389]
Ay=c[979]
Z=c[364]
A_=c[995]
A8=c[902]
A0=c[565]
T=c[353]
A9=c[1002]
Aa=c[725]
Az=c[985]
AA=c[996]
AB=c[941]
R=c[400]
AC=c[681]
A=a.updateHolder(c[42],A)
I=c[1045]
E=c[69]
K=c[716]
AD=c[833]
AE=c[1046]
Ab=c[341]
D=c[237]
AF=c[186]
O=c[233]
M=c[899]
AG=c[345]
A1=c[275]
P=c[192]
AH=c[218]
F=c[896]
AI=c[337]
A2=c[437]
AJ=c[346]
Q=c[217]
Ac=c[906]
AK=c[904]
Ad=c[180]
W=c[209]
AL=c[937]
AM=c[934]
AN=c[935]
Ae=c[936]
AO=c[621]
S=c[330]
AP=c[911]
X=c[314]
U=c[365]
AQ=c[436]
AR=c[933]
AS=c[909]
AT=c[961]
Af=c[305]
AU=c[254]
Y=c[256]
N=c[357]
AV=c[925]
AW=c[342]
AX=c[224]
Ag=c[900]
Ah=c[901]
AY=c[313]
Ai=c[219]
Aj=c[223]
AZ=c[269]
B_=c[230]
B0=c[929]
B1=c[930]
B2=c[1005]
B3=c[202]
B4=c[921]
G=c[351]
L=c[369]
B5=c[938]
B6=c[939]
B7=c[948]
B8=c[954]
Ak=c[266]
B9=c[155]
A3=c[576]
Ba=c[944]
Bb=c[257]
Bc=c[1024]
Bd=c[877]
Be=c[957]
A4=c[958]
Al=c[960]
A5=c[959]
A6=c[215]
Bf=c[165]
Bg=c[125]
Bh=c[586]
Bi=c[963]
Bj=c[176]
A.c3a.prototype={
p(){return new A.c3K()}}
A.c3K.prototype={
geo(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.az(x.ax.c.b,w)
v=this.d=new G.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
gj1(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.az(x.ax.c.c,w)
v=this.e=new G.cA(new B.dH(w,C.cM,C.bH),$.a6())}return v},
m(){var x=this.geo(),w=$.a6()
x.k1$=w
x.id$=0
x=this.gj1()
x.k1$=w
x.id$=0
this.R()},
cnn(){var x,w=this,v=null,u=w.a
if(u.c.a.c.oM(u.d).length===0)return E.a6q(C.ay,Ay.xx,v,B.d(new D.e(w.a.c.a.c.b.b).i("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v)
u=w.c
u.toString
x=E.d9(u)
if(x==null)x=$.d6()
u=w.a
return new O.rd(u.c.a.c,u.d,new A.iMD(x),new A.iMF(w),M.lO,v)},
cnt(){return new AX.rk(new A.iOH(this),new A.iOI(this),null)},
ci(){var x=0,w=B.ah(y.H),v=this
var $async$ci=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.a.c.bO(),$async$ci)
case 2:if(e&&v.c!=null)v.a.c.a.c.cY(null)
return B.af(null,w)}})
return B.ag($async$ci,w)},
di(d){return this.cRY(d)},
kC(){return this.di(null)},
cRY(d){var x=0,w=B.ah(y.H),v,u=this,t
var $async$di=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(u.a.c.bO(),$async$di)
case 3:if(!f||u.c==null){x=1
break}t=u.a
if(d==null)t.c.a.c.cY(null)
else{t=t.c.a.c
t.c.d=B.bZ([d],y.N)
t.cY(null)}case 1:return B.af(v,w)}})
return B.ag($async$di,w)},
cno(d){var x=this,w=x.a.c.a.c
return new E.bIo(B.a([new E.U7(new D.e(w.b.b).i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),x.gkB()),new E.U7(w.bR(d.d),new A.iN5(x,d)),new E.U7(D.az(d.b,x.a.c.a.c.b.b),null)],y.j),null)},
cnp(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.c
p.toString
x=E.d9(p)
if(x==null)x=$.d6()
p=d.c
w=B.a([E.o_j(1.3333333333333333,new Ai.rO(d,B.O(B.bu(B.aS(D.m3(p.a[0])===F.dX?Ag.eO:Ah.f8,q,q,q,q,q,q,q,q,q,q,q,q,q),new B.bc(20,q,q,q,q,x.a.w,q,q,q)),q,q),A2.iq,q),q)],y.p)
v=d.w
u=v<1
if(u)w.push(E.o_C(28,q,v))
t=r.a.c.a.c.b.b
p=B.d(D.az(p,t),q,q,2,C.W,q,q,q,q,q,q,q,q,q,q,q)
if(u)v=new D.e(t).pC(v)
else{v=new D.e(t).jS(d.d)
t=r.a.c.a.c
s=t.b.b===F.ab?"\u060c ":" \xb7 "
t=v+s+t.bS(d.e)
v=t}v=B.d(v,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
t=u?E.y5(A8.nb,new A.iNn(r,d),!1,q,new D.e(r.a.c.a.c.b.b).i("Cancel upload","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0641\u0639","\u30a2\u30c3\u30d7\u30ed\u30fc\u30c9\u3092\u4e2d\u6b62","Hochladen abbrechen")):q
u=u?q:new A.iNp(r,e,d)
return E.vo(new B.a5(!0,new B.u(64,q,new B.ac(C.H,q,C.a_,C.m,w,q),q),q),u,!1,v,p,t)},
cnm(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a.c.a.c.p_(d.a),o=B.a([],y.J)
for(x=p.length,w=0;w<p.length;p.length===x||(0,B.F)(p),++w){v=p[w]
if(!(v.w<1))o.push(v)}x=new D.e(r.a.c.a.c.b.b).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge")
u=y.p
t=B.a([],u)
if(p.length!==0){u=B.a([],u)
for(s=p.length,w=0;w<p.length;p.length===s||(0,B.F)(p),++w)u.push(r.cnp(p[w],o))
t.push(E.awI(u,q))}t.push(new O.qw(new A.iLY(r,d),new A.iM_(r,d,e),q))
return E.DN(B.h(t,C.k,q,C.b,C.j,12,C.c),q,!0,q,q,q,x,!1,!1)},
cns(d,e){var x=this.c
x.toString
return E.cw4(new A.iOd(this,d,e),x,!1,new D.e(this.a.c.a.c.b.b).i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),y.H)},
cnr(d){var x,w,v=this,u=null,t=v.a.c.a.c.jW(d.a)
if(t==null||v.c==null)return
x=v.a.c.gej()
w=v.c
w.toString
x=$.aF.CW$.x.v(0,x.c)
if(x==null)x=w
w=v.a.c.a.c.b.b
E.eBV(x,B.d(new D.e(w).pl(D.az(d.c,w)),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),B.d(new D.e(v.a.c.a.c.b.b).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),new A.iO7(v,t))},
h(d){return new B.bf(new A.iUq(this,d),null,this.a.c.a.c,null)}}
A.dR8.prototype={
h(d){return new B.n(C.dG,this.c,null)}}
A.aZG.prototype={
p(){return new A.es9()},
k0(d){return this.f.$1(d)}}
A.es9.prototype={
gdZ(){var x=this.d
return x===$?this.d=AY.mP(this.a.e):x},
m(){var x=this.gdZ(),w=x.c
w.k1$=$.a6()
w.id$=0
x.cL()
this.R()},
h(d){var x,w,v,u=this,t=u.a.c.a.c,s=t.b.b,r=E.d9(d)
if(r==null)r=$.d6()
x=B.X(d,C.a2,y.w).w
w=u.a.d
v=u.gdZ()
return new Q.tU(v,u.a.d.length,new B.bf(new A.mfj(u,w,new D.e(s),x.a.a<600,t,r),null,v,null),null)}}
A.dAi.prototype={
aL(d){var x=new A.cg5(0,null,null,new B.bg(),B.aU())
x.aK()
return x}}
A.WM.prototype={}
A.cg5.prototype={
eu(d){if(!(d.b instanceof A.WM))d.b=new A.WM(null,null,C.K)},
axs(d){return C.d.aO(this.hc(),0,new A.klr(d))},
b_(d){return C.d.aO(this.hc(),0,new A.klw(d))},
aS(d){return C.d.aO(this.hc(),0,new A.klu(d))},
aQ(d){return this.axs(new A.klv(d))},
aW(d){return this.axs(new A.klt(d))},
c8(d){var x=d.b
return d.aE(new B.D(x,this.axs(new A.kls(B.dp(null,x)))))},
by(){var x,w,v,u,t,s,r,q,p=this,o=y.g,n=o.a(B.P.prototype.ga6.call(p)).b,m=p.hc()
for(x=H.a0(m,0,y.x),w=J.Q(x.a),x=x.b,v=new H.a1(w,x),u=y.L,t=0;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gG()):B.N(B.a_())
r=s.b
r.bk(new B.B(n,n,s.a===m.length-1?Math.max(0,o.a(B.P.prototype.ga6.call(p)).c-t):0,1/0),!0)
q=r.b
q.toString
u.a(q).a=new B.p(0,t)
q=r.fy
t+=(q==null?B.N(B.cy("RenderBox was not laid out: "+B.b2(r).N(0)+"#"+B.dd(r))):q).b}p.fy=o.a(B.P.prototype.ga6.call(p)).aE(new B.D(n,t))},
cP(d,e){return this.hO(d,e)},
J(d,e){return this.hB(d,e)}}
A.aY4.prototype={
p(){return new A.ccS(this.$ti.l("ccS<1>"))}}
A.ccS.prototype={
h(d){var x,w,v,u,t,s,r=this,q=r.a.c,p=r.$ti,o=B.a([],p.l("o<a_D<1>>"))
for(x=r.a.d,w=x.length,v=p.l("a_D<1>"),u=0;u<w;++u){t=x[u]
o.push(new E.a_D(t,r.a.e.$1(t),v))}s=r.d
if(s===$)s=r.d=r.a.f
return B.h(B.a([E.o_w(s,new A.jRs(r),o,q,p.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aWM.prototype={
p(){return new A.c3Z()}}
A.c3Z.prototype={
gc9(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.at
w=$.ds()
v=O.uH(x.j(0,B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0))?w:u.a.c.at)
u.d!==$&&B.aL()
u.d=v
t=v}return t},
m(){var x=this.gc9()
x.k1$=$.a6()
x.id$=0
this.R()},
h(d){return new B.bf(new A.iXn(this),null,this.gc9(),null)}}
A.KD.prototype={
h(d){return B.b8(B.O(B.bu(this.c,Be.LB),null,null),24,null)}}
A.bpe.prototype={
h(d){var x,w,v,u,t=null,s=E.d9(d)
if(s==null)s=$.d6()
x=C.q.a5(C.d.ec(F.bi,new A.jYi(this)),3)
w=B.b0(x===0?999:1.5)
v=x===2
u=new B.aj(new B.am(s.a.e,t,t,w,t,t,t,C.V),C.S,B.b8(t,v?7:8,t),t)
return B.b8(B.O(v?Ab.nl(0.785398,u):u,t,t),14,t)}}
A.dLd.prototype={
aL(d){var x=new A.e0Y(this.e,null,new B.bg(),B.aU())
x.aK()
x.sbr(null)
return x},
aZ(d,e){var x=this.e
e.scKI(x)
return x}}
A.e0Y.prototype={
scKI(d){if(d===this.A)return
this.A=d
this.af()},
hV(d){return this.gM().b/2+this.A},
fR(d,e){return this.a0(C.aE,d,this.gc4()).b/2+this.A}}
A.c9_.prototype={
h(d){var x,w,v,u,t=null,s=E.d9(d)
if(s==null)s=$.d6()
x=this.c
w=x?K.Ct:K.rm
v=x?A3.fG:C.n
u=x?K.tN:t
x=x?K.tN:t
x=E.a_y(w,v,s.a,s.c,t,x).cAQ(0,0)
return E.h8(t,!1,B.b8(t,this.d,t),t,w,x,999,!1,v,u)}}
A.clu.prototype={
h(d){var x=null
return A.fAZ(x,x,x,this.c,this.e,x,this.d)}}
A.Xs.prototype={
y_(d){var x=d?this.a:null
return new B.aK(new A.kFK(this),x)},
rE(){return this.y_(!0)},
h(d){var x=null
return B.h(B.a([E.bIM(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),this.y_(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.esZ.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.d9(a9)
if(a8==null)a8=$.d6()
x=a8.a
w=$.ds()
v=B.V(B.ar(w),B.au(w),B.aG(w)+(1-B.b9(w)),0,0,0,0)
u=this.d
t=C.d.aO(u,0,new A.mhS())
s=t<=0?60:C.i.a3(S.Vg(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b.z
p=x.w
o=B.d(r.aP(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.cH(p,Z.a7),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=H.a0(u,0,y.bL),l=J.Q(u.a),u=u.b,k=new H.a1(l,u),j=y.O,i=this.e,h=x.r,g=r.a===F.ab,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gG()):B.N(B.a_())
a0=d.a
a1=d.b
d=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
d=r.gcv()[B.b9(d)-1]
a2=r.aP(a1)
a3=""+a0
a4=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
a5=(g?F.ch[B.b9(a5)-1]:r.gcv()[B.b9(a5)-1])[0]}else{a5=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
a5=g?F.ch[B.b9(a5)-1]:r.gcv()[B.b9(a5)-1]}a6=B.V(B.ar(v),B.au(v),B.aG(v)+a0,0,0,0,0)
a3=B.h(B.a([new G.bt(1,C.aa,new A.duy(a1/s,a4,new H.aB("today-day-slot-"+a3,j)),a7),new B.M(a5,a7,q.u(a6.a===f&&a6.b===e&&a6.c===w?h:p),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new H.aB("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new G.bt(1,C.aa,new B.dl(new B.fP(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.fyh(B.h(B.a([o,G.R(G.C(m,C.k,A4.B3,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),M.jb)}}
A.duy.prototype={
h(d){var x=null
return B.O(new B.u(14,x,new H.a4(new A.iEu(this),x),x),x,x)}}
A.bul.prototype={
gej(){var x=this.d
return x===$?this.d=AF.Ae(new A.mnZ()):x},
m(){var x=this.e
x.k1$=$.a6()
x.id$=0
this.R()},
bO(){var x=0,w=B.ah(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$bO=B.ai(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.ax
if((p==null?null:p.ghW())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.a9(E.cw4(new A.mnE(r),p,!1,null,y.y),$async$bO)
case 6:q=e
p=!1
if(r.c!=null)if(q!=null)p=!q||r.a.c.jE()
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
case 5:case 1:return B.af(v,w)
case 2:return B.ae(t.at(-1),w)}})
return B.ag($async$bO,w)},
bq(d){return this.bpj(d)},
bpj(d){var x=0,w=B.ah(y.H),v,u=this,t
var $async$bq=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:x=3
return B.a9(u.bO(),$async$bq)
case 3:if(!f||u.c==null){x=1
break}t=u.a.c
x=t.ax!=null?4:5
break
case 4:t.cY(null)
x=6
return B.a9($.aF.gpW(),$async$bq)
case 6:case 5:if(u.c!=null)u.a.c.fh(d)
case 1:return B.af(v,w)}})
return B.ag($async$bq,w)},
d3(d){return this.cNC(d)},
cNC(d){var x=0,w=B.ah(y.H),v=this,u,t
var $async$d3=B.ai(function(e,f){if(e===1)return B.ae(f,w)
for(;;)switch(x){case 0:u=v.a.c.ax
u=u==null?null:u.c.a
t=u!==d.a
if(t){x=2
break}else f=t
x=3
break
case 2:x=4
return B.a9(v.bO(),$async$d3)
case 4:f=f&&v.c!=null
case 3:if(f)v.a.c.cY(d)
return B.af(null,w)}})
return B.ag($async$d3,w)},
ht(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===F.d_){v=v.ax
v=(v==null?w:v.ghW())===!0&&x.a.c.jE()}else v=u
else v=u
else v=u
if(v){AH.wV()
v=x.gej()
u=x.c
u.toString
v=$.aF.CW$.x.v(0,v.c)
if(v==null)v=u
E.eBV(v,B.d(new D.e(x.a.c.b.b).i("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
ek(){var x=0,w=B.ah(y.H),v=this,u
var $async$ek=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:x=2
return B.a9(v.bq(F.bl),$async$ek)
case 2:if(v.c!=null&&v.a.c.r===F.bl){u=v.a.c
u.fh(F.bl)
u.cy=0
u.V()}return B.af(null,w)}})
return B.ag($async$ek,w)},
ii(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.cy!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).i("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=new D.e(n).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=0;u<4;++u){t=F.bJ[u]
s=new D.e(p.a.c.b.b)
r=t.a
v.push(new E.Pt([s.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.i("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r],new A.moC(p,t),C.ap,o,new B.c4(A7.rJ[r],o,o,o,o,o,o,o,o,o,o,o,o,o)))}v.push(new E.Pt(new D.e(p.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.lN2(p),C.ap,o,R.e4))
v.push(new E.Pt(new D.e(p.a.c.b.b).i("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.giy(),C.ap,o,B6.Cw))
s=p.a.c
if(s.ax!=null){s=new D.e(s.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=P.eC()
v.push(new E.Pt(s,p.gir(),C.ap,A1.iI(r,new B.cI(C.cV,!P.eC(),!1,!1,q,C.aP),!0),I.dEY))}E.eBU(x,v,n,w)},
giP(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.X(r,C.a2,y.w).w
x=u.glf()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).i(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.a_E(E.y5(B.aS(A0.hl,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,r),r)}else{r=new D.e(w.c.b.b).i(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.eC()
v=r+"  "+A1.iI(w,new B.cI(C.fl,!P.eC(),!1,!1,v,C.aP),!0)
v=E.a_E(E.y5(B.aS(AK.rp,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,v),v)
r=v}return r},
jZ(d){var x,w,v,u,t=null,s=this.a.c
switch(s.Q.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).i("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).i("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a6q(B.a([E.kN(B.d(S.T(v).gi2(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B5.vs,!1,t,s.ge0())],y.p),I.dFc,x,w,K.rn)
s=w
break
case 0:s=new D.e(s.b.b).i("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cEM)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bf(new A.mmf(this),null,this.a.c,null)}}
A.Ik.prototype={
p(){return new A.e7G(new B.fA(0,!0,null,null,null,B.a([],y.F),$.a6()))}}
A.e7G.prototype={
m(){this.d.m()
this.R()},
h(d){var x,w,v,u,t,s=this,r=null,q=B.X(d,C.a2,y.w).w.a.a<600?16:24,p=new A.kEC(s),o=s.a
if(o.f){x=s.d
w=o.e==null?96:q
v=E.o_z(G.a3(p.$1(o.c),C.m,x,C.t,r,r,new B.K(q,q,q,w),r,r,r,!1,C.w),x)}else v=new B.n(new B.K(q,q,q,0),p.$1(o.c),r)
o=s.a.d
x=y.p
w=B.a([],x)
u=s.a.d
if(u!=null)w.push(u)
w.push(G.R(v,1))
t=s.a.e
if(t!=null)w.push(new S.nT(r,B.h(B.a([I.aBU,new B.n(new B.K(q,12,q,12),p.$1(t),r)],x),C.k,r,C.b,C.j,0,C.c),r))
return H.es(!0,B.h(w,C.k,r,C.b,C.j,0,C.c),!0,!1,C.G,!0,o==null)}}
A.ehp.prototype={
h(d){var x=null,w=E.d9(d)
if(w==null)w=$.d6()
return B.J(x,x,x,G.C(B.a([E.h8(x,!1,B.b8(B.O(B.aS(B4.rq,x,x,w.a.r,x,x,x,x,x,x,x,18,x,x),x,x),36,x),x,K.kR,x,999,!1,A3.fG,x),new G.at(1,C.R,B.d("Stint",x,x,x,x,x,x,x,x,x,w.b.d,x,x,x,x,x),x)],y.p),C.h,x,C.b,C.j,12,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,"Stint",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.aW_.prototype={
h(d){return new B.a5(!0,E.nAu(A.pci(this.d),null,36,null),null)}}
A.bUF.prototype={
p(){return new A.ehf(new B.aq(null,y.t))}}
A.ehf.prototype={
gfC(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.pf()
w=O.v_(x,v.a.c,$.oCL())
w.dt()
v.d!==$&&B.aL()
v.d=w
u=w}return u},
m(){this.gfC().m()
this.R()},
h(d){return new B.bf(new A.l_E(this),null,this.gfC().b,null)}}
A.cq2.prototype={
p(){var x=null,w=y.cl
return new A.bul(new G.cA(L.bx,$.a6()),new B.aq(x,y.u),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w),new B.aq(x,w))}}
A.ex7.prototype={
aV(d){var x,w,v
this.dM(d)
x=this.a_$
for(w=y.L;x!=null;){x.aV(d)
v=x.b
v.toString
x=w.a(v).ad$}},
az(){var x,w,v
this.dN()
x=this.a_$
for(w=y.L;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.ex8.prototype={}
var z=a.updateTypes(["~(f5)","t(t)","y(by)","DM(c)","a_z()","~()","eH(c,B)","~(eB?)","b4<~>()","~(W<dA>)","a4()","~(er)","bb(c,cA,~()?)","Aa<~>(fL)","a4(c,b?)","kq<l>(c,B)","a_B<~>(b(c))","Ik(c)","b7K(c,y)","b4<~>(ep)","b7U()","cm(c,x)","a6o(c,U<x>)","a_x(c,ck)","aZG(c)","b7W(c,ck)","awF<by>(c,b?)","M(c,by,cG<by>)","b(c,ck)","ew(c,b?)","~(e0)","~(e2)","ko<a8?>(c,b?)","fj(c)","~(~(f5))","ew(c,B)","hE(c,b?)","b4<~>([l?])","~(fN)","aWM(c)","~(eY)","l(ef)","~(ef)","l(t,fp)","l(by)","b(c,by)","awE(c,+comment,opensDay,position(+at,id,person,status,task,text(aZ,l,l,e7?,l,+(l,l,l,l)),y,jg))","Xs(c,ib<aZ>)","tC(c)","tC(c,B)","b4<~>(by)","DM(c,b?)","a6s(b)","awD(c,b?)","ew(c)"])
A.iMD.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.z.u(w.a.w),C.a1,x,x,x,x)},
$S:62}
A.iMF.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.az(t[5],u)
x=t[2]
w=x==="maya"?N.ck:N.fc
x=v.bS(x)
v=t[0]
return E.oN2(null,e.c,x,w,t[3],u,v)},
$S:z+46}
A.iOH.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mh(x.d,d)},
$S:1}
A.iOI.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a,s=t.a.c.a.c.b.b
return G.C(B.a([G.R(E.Py(C.ap,!1,e,!0,x,x,x,new D.e(s).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,!1,new D.e(s).i(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.y5(AB.qq,f,!1,x,new D.e(t.a.c.a.c.b.b).i("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cw,x,C.b,C.j,8,x,x)},
$S:z+12}
A.iN5.prototype={
$0(){return this.a.di(this.b.d)},
$S:0}
A.iNn.prototype={
$0(){return this.a.a.c.a.c.jW(this.b.a)},
$S:0}
A.iNp.prototype={
$0(){var x=this.b
return this.a.cns(x,C.d.dU(x,this.c))},
$S:0}
A.iLY.prototype={
$1(d){return this.a.a.c.a.c.mf(this.b.a,d)},
$S:97}
A.iM_.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c.a.c.b.b,u=B.d(new D.e(v).i("Add files","\u0625\u0636\u0627\u0641\u0629 \u0645\u0644\u0641\u0627\u062a","\u30d5\u30a1\u30a4\u30eb\u3092\u8ffd\u52a0","Dateien hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.o_e(u,e,C.ap,x,B.d(!this.c?new D.e(v).i("Drop files here, or add them from your device.","\u0623\u0641\u0644\u062a \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u0647\u0646\u0627 \u0623\u0648 \u0623\u0636\u0641\u0647\u0627 \u0645\u0646 \u062c\u0647\u0627\u0632\u0643.","\u3053\u3053\u306b\u30d5\u30a1\u30a4\u30eb\u3092\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u304b\u3001\u30c7\u30d0\u30a4\u30b9\u304b\u3089\u8ffd\u52a0\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Dateien hier ablegen oder vom Ger\xe4t hinzuf\xfcgen."):new D.e(v).i("Proofs and photos from the site.","\u0646\u0645\u0627\u0630\u062c \u0648\u0635\u0648\u0631 \u0645\u0646 \u0627\u0644\u0645\u0648\u0642\u0639.","\u6821\u6b63\u5237\u308a\u3084\u73fe\u5730\u306e\u5199\u771f\u306a\u3069\u3002","Korrekturen und Fotos vom Ort."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.iLt(w,this.b),x)},
$S:z+18}
A.iLt.prototype={
$0(){return this.a.a.c.a.c.nC(this.b.a)},
$S:0}
A.iOd.prototype={
$1(d){var x=this.a
return new A.aZG(x.a.c,this.b,this.c,x.gcnq(),null)},
$S:z+24}
A.iO7.prototype={
$0(){var x=this.a.a.c.a.c,w=x.a
w.ps(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.iUq.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.ax
if(v==null||v.c.a!==w.d)return C.ai
return new B.bf(new A.iTN(x,v,this.b),null,v,null)},
$S:11}
A.iTN.prototype={
$2(c7,c8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=this,d=null,a0="Task details",a1="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a2="Comments",a3="\u0627\u0644\u062a\u0639\u0644\u064a\u0642\u0627\u062a",a4="Kommentare",a5="Estimate (minutes)",a6="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a7="Sch\xe4tzung (Minuten)",a8="Priority",a9="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",b0="Priorit\xe4t",b1="Erledigt",b2="Reminder",b3="Erinnerung",b4="Reminder time",b5="\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631",b6="\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b",b7="Erinnerungszeit",b8=e.b,b9=b8.b,c0=!b9,c1=c0&&e.a.a.c.a.c.x===F.h0,c2=B.X(c7,C.a2,y.w).w.a.a<600,c3=b8.c,c4=b8.d?b8.ju(new D.e(e.a.a.c.a.c.b.b)):C.dH,c5=e.a,c6=c5.a
c6=B.d(b9?new D.e(c6.c.a.c.b.b).i("New task","\u0645\u0647\u0645\u0629 \u062c\u062f\u064a\u062f\u0629","\u65b0\u3057\u3044\u30bf\u30b9\u30af","Neue Aufgabe"):new D.e(c6.c.a.c.b.b).i(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
c6=E.b7G(C.ay,E.y5(A_.Cx,c5.giC(),!1,d,S.T(c7).gdC()),c6)
if(c1)b9=c5.cnt()
else{b9=c2?1/0:d
x=c5.a.c.c
x.toString
w=P.eC()
w=A1.iI(x,new B.cI(C.cV,!P.eC(),!1,!1,w,C.aP),!0)
x=b8.ghW()?c5.a.c.gir():d
w=new B.a7(C.aH,d,d,new B.u(b9,d,E.a_E(E.Bh(!1,B.d(new D.e(c5.a.c.a.c.b.b).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),Az.pu,!1,d,x),w),d),d)
b9=w}x=y.p
w=B.a([],x)
if(c0&&!c2)w.push(c5.cno(b8.a))
if(c0){v=new D.e(c5.a.c.a.c.b.b).i(a0,a1,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
u=B.S(e.c,C.z)
u=u==null?d:u.gS()
u=(u==null?C.y:u).Z(1)
t=c5.a.c.a.c
s=t.x
r=B.d(new D.e(t.b.b).i("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
t=t.pB(b8.c.a)
q=c5.a
if(t===0)t=B.d(new D.e(q.c.a.c.b.b).i(a2,a3,"\u30b3\u30e1\u30f3\u30c8",a4),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
else{q=q.c.a.c.b.b
p=new D.e(q).i(a2,a3,"\u30b3\u30e1\u30f3\u30c8",a4)
q=new D.e(q)
o=q.i(", ","\u060c ","\u3001",", ")
q=q.q7(t)
p=B.h3(B.b6(B.a([B9.Sj(new B.n(Bc.qh,E.nZY(d,new D.e(c5.a.c.a.c.b.b).cR(t),d),d),o+q)],y.R),d,d,d,d,d,d,d,d,d,p),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
t=p}w.push(E.nAI(u>1.4,new A.iQ1(c5),s.a,v,B.a([r,t],x)))}if(c1)w.push(c5.cnn())
else{v=E.cOi(d,B.d(c3.a,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,!1,d)
u=new D.e(c5.a.c.a.c.b.b).i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.Py(C.ap,!1,c5.geo(),!0,c4.v(0,"title"),d,d,d,d,d,u,d,1,d,!1,new A.iQ2(c5,b8),d,d,d,!1,d,d,d,d,d)
t=new D.e(c5.a.c.a.c.b.b).i("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.Py(C.ap,!1,c5.gj1(),!0,d,d,d,d,d,d,t,d,7,3,!1,new A.iQ3(c5,b8),d,d,d,!1,d,d,d,d,d)
s=new D.e(c5.a.c.a.c.b.b).i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.V(2020,1,1,0,0,0,0)
q=B.V(2040,12,31,0,0,0,0)
q=E.o_8(c4.v(0,"due"),r,s,q,b8.grm(),c3.f)
s=new D.e(c5.a.c.a.c.b.b).i(a5,a6,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a7)
r=c4.v(0,"estimate")
p=C.q.F(c3.r,5,480)
o=c5.a.c.a.c.b.b
p=E.o_o(r,s,480,5,new A.iQ4(b8,c3),new D.e(o).i(a5,a6,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a7),5,p)
s=new D.e(o).i(a8,a9,"\u512a\u5148\u5ea6",b0)
o=new D.e(o).i(a8,a9,"\u512a\u5148\u5ea6",b0)
r=B.a([],y.i)
for(n=y.W,m=0;m<3;++m){l=F.iV[m]
k=new D.e(c5.a.c.a.c.b.b)
r.push(new E.DO(l,[k.i("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),k.i("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),k.i("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][l.a],d,n))}s=E.DN(E.nAH(new A.iQ5(b8,c3),r,o,c3.w,y.aw),d,!0,d,d,d,s,!1,!1)
r=new D.e(c5.a.c.a.c.b.b).i("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
o=B.a([],x)
for(n=c3.x,m=0;m<3;++m){j=F.bO[m]
k=new D.e(c5.a.c.a.c.b.b)
o.push(new E.bIq(new B.M([k.i("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.i("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.i("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,n.k(0,j),new A.iQ6(b8,j),d,d))}r=E.DN(new B.a7(C.C,d,d,Af.hJ(o,L.at,C.x,8,8),d),d,!0,d,d,d,r,!1,!1)
o=c5.a.c.a.c.b.b
n=c3.z
o=B.a([E.vo(d,d,!1,d,new B.a5(!0,B.d(new D.e(o).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",b1),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d),E.o_1(!1,d,new A.iQ8(b8,c3),new D.e(o).i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",b1),c3.y)),E.vo(d,d,!1,d,new B.a5(!0,B.d(new D.e(o).i(b2,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",b3),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d),E.o_E(d,new A.iQ9(b8,c3),new D.e(o).i(b2,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",b3),n))],x)
if(n){n=c5.a.c.a.c.b.b
k=B.d(new D.e(n).i(b4,b5,b6,b7),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
i=c3.Q
h=C.q.cu(i,60)
i=C.q.a5(i,60)
o.push(E.vo(d,d,!1,d,new B.a5(!0,k,d),E.nAK(!0,d,d,new A.iQa(b8),new D.e(n).i(b4,b5,b6,b7),new S.eB(h,i,0))))}v=B.a([new B.a7(C.C,d,d,v,d),u,t,new H.a4(new A.iQb(c5,c3,c4,b8),d),q,new B.a7(C.C,d,d,new B.u(220,d,p,d),d),s,r,E.awI(o,d)],x)
if(c0){b8=b8.a
c0=c5.cnm(b8,c2)
g=c5.a.c.a.c.a.f.$0()
f=c5.a.c.a.c.pA(b8.a,g)
u=c5.a.c.a.c
t=new D.e(u.b.b).i("Created by","\u0623\u0646\u0634\u0623\u0647\u0627","\u4f5c\u6210\u8005","Erstellt von")
u=B.d(u.bS(b8.as),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
s=c5.a.c.a.c.b.b
r=new D.e(s).i("Created","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0625\u0646\u0634\u0627\u0621","\u4f5c\u6210\u65e5\u6642","Erstellt")
s=B.d(new D.e(s).hU(b8.at,g),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
q=c5.a.c.a.c.b.b
p=new D.e(q).i("Last edited","\u0622\u062e\u0631 \u062a\u0639\u062f\u064a\u0644","\u6700\u7d42\u66f4\u65b0","Zuletzt bearbeitet")
b8=B.d(new D.e(q).hU(b8.ax,g),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
q=c5.a.c.a.c.b.b
o=new D.e(q).i("Time tracked","\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Zeit")
C.d.D(v,B.a([c0,E.o_a(B.a([new E.Pu(t,u),new E.Pu(r,s),new E.Pu(p,b8),new E.Pu(o,B.d(f===0?new D.e(q).i("None yet","\u0644\u0627 \u0634\u064a\u0621 \u0628\u0639\u062f","\u307e\u3060\u3042\u308a\u307e\u305b\u3093","Noch keine"):new D.e(q).aP(f),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))],y.m))],x))}C.d.D(w,v)}return G.q1(!1,new A.Ik(B.h(w,C.k,d,C.b,C.j,24,C.c),c6,b9,!0,720,d),new A.iQc(c5),y.X)},
$S:z+32}
A.iQc.prototype={
$2(d,e){if(!d)this.a.ci()},
$S:90}
A.iQ1.prototype={
$1(d){return this.a.a.c.a.c.qX(Ba.lI[d])},
$S:2}
A.iQ2.prototype={
$1(d){return this.b.pu(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iQ3.prototype={
$1(d){return this.b.pp(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iQb.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gS()
w=(x==null?C.y:x).Z(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=m.c
s=t.v(0,"project")
r=y.s
q=B.a([],r)
for(p=0;p<3;++p)q.push(F.bi[p].a)
o=m.d
n=y.N
q=E.nAx(x.a.c.a.c.gkT(),s,l,v,new A.iPn(o,u),q,u.d,n)
v=x.a.c.a.c.b.b
s=new D.e(v).i("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).i("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=t.v(0,"assignee")
r=B.a([],r)
for(p=0;p<5;++p)r.push(F.bb[p].a)
return G.bh(L.L,B.a([new B.u(k,l,q,l),new B.u(k,l,E.nAx(x.a.c.a.c.gj2(),t,v,s,new A.iPo(o,u),r,u.e,n),l)],y.p),L.at,C.x,L.L,24,16,l)},
$S:z+6}
A.iPn.prototype={
$1(d){var x=this.a
x.c=this.b.pc(d)
x.V()
return null},
$S:1}
A.iPo.prototype={
$1(d){var x=this.a
x.c=this.b.p8(d)
x.V()
return null},
$S:1}
A.iQ4.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=this.b.p9(C.i.a3(d))
x.V()}},
$S:96}
A.iQ5.prototype={
$1(d){var x=this.a
x.c=this.b.pb(d)
x.V()
return null},
$S:z+11}
A.iQ6.prototype={
$1(d){return this.a.nw(this.b)},
$S:3}
A.iQ8.prototype={
$1(d){var x=this.a
x.c=this.b.nq(d===!0)
x.V()
return null},
$S:25}
A.iQ9.prototype={
$1(d){var x=this.a
x.c=this.b.nE(d)
x.V()
return null},
$S:3}
A.iQa.prototype={
$1(d){var x
if(d!=null){x=this.a
x.c=x.c.pd(d.a*60+d.b)
x.V()}},
$S:z+7}
A.mfj.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this,p=null,o=q.b,n=q.a,m=n.gdZ(),l=o[C.q.F(m.b,0,o.length-1)],k=q.c,j=E.Bh(!1,B.d(k.i("Close","\u0625\u063a\u0644\u0627\u0642","\u9589\u3058\u308b","Schlie\xdfen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,new A.meE(d)),i=q.d,h=i?p:A9.Cy,g=E.kN(B.d(k.i("Remove file","\u0625\u0632\u0627\u0644\u0629 \u0627\u0644\u0645\u0644\u0641","\u30d5\u30a1\u30a4\u30eb\u3092\u524a\u9664","Datei entfernen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),h,!0,p,new A.meF(n,d,l))
h=Ar.dV(p,p,p,p,p,p,p,p,p,p,p,new B.aE(new B.D(Aj.n8(d,260,48,720),1/0),y.as),p,p,p,p,p,p,p,p,p,As.aJ,p,p)
x=k.a
w=B.d(D.az(l.c,x),p,p,1,C.W,p,p,p,p,p,p,p,p,p,p,p)
v=E.o_0(1.3333333333333333,m,new A.meG(n,o),o.length,k.i("Attachments","\u0627\u0644\u0645\u0631\u0641\u0642\u0627\u062a","\u6dfb\u4ed8\u30d5\u30a1\u30a4\u30eb","Anh\xe4nge"),!1)
u=y.p
t=B.a([],u)
s=!i
if(s){r=k.i("Previous file","\u0627\u0644\u0645\u0644\u0641 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u30d5\u30a1\u30a4\u30eb","Vorherige Datei")
t.push(E.y5(A_.Cx,m.b>0?new A.meH(n):p,!1,p,r))}r=o.length
t.push(new G.at(1,C.R,E.o_p(m.gbdS(),m.b,r),p))
if(s){s=k.i("Next file","\u0627\u0644\u0645\u0644\u0641 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u30d5\u30a1\u30a4\u30eb","N\xe4chste Datei")
t.push(E.y5(A_.LE,m.b<o.length-1?new A.meI(n):p,!1,p,s))}o=G.C(t,C.h,p,C.bK,C.j,0,p,p)
n=k.jS(l.d)
m=x===F.ab
x=m?"\u060c ":" \xb7 "
t=q.e
s=t.bS(l.e)
t=t.a.f.$0()
m=m?"\u060c ":" \xb7 "
r=q.f
r=B.a([v,o,B.d(n+x+(s+m+k.hU(l.f,t)),p,p,p,p,p,p,p,p,p,r.b.z.u(r.a.w),p,p,p,p,p)],u)
if(i)r.push(G.C(B.a([G.R(g,1),G.R(j,1)],u),C.h,p,C.b,C.j,10,p,p))
o=B.h(r,C.k,p,C.b,C.f,12,C.c)
return new E.DM(w,o,i?C.ay:B.a([g,j],u),h,p)},
$S:z+51}
A.meE.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.meF.prototype={
$0(){B.ay(this.b,!1).aI(null)
this.a.a.k0(this.c)},
$S:0}
A.meG.prototype={
$2(d,e){var x,w,v,u,t,s=null,r=this.a,q=this.b[e],p=r.c
p.toString
x=E.d9(p)
if(x==null)x=$.d6()
r=r.a.c.a.c.b.b
p=q.c
w=D.m3(p.a[0])===F.dX?Ag.eO:Ah.f8
v=x.a.w
u=x.b
t=B.h(B.a([B.aS(w,s,s,v,s,s,s,s,s,s,s,40,s,s),B.d(O.v8(q),s,s,s,s,s,s,s,s,s,u.x,s,s,s,s,s),B.d(new D.e(r).i("No preview","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0639\u0627\u064a\u0646\u0629","\u30d7\u30ec\u30d3\u30e5\u30fc\u306a\u3057","Keine Vorschau"),s,s,s,s,s,s,s,s,s,u.z.u(v),s,s,s,s,s)],y.p),C.h,s,C.b,C.f,8,C.c)
r=D.az(p,r)
return B.J(s,s,s,new Ai.rO(q,B.O(t,s,s),A2.i4,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,q.r!=null,s,s,s,s,s,r,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)},
$S:53}
A.meH.prototype={
$0(){var x=this.a.gdZ()
return x.nW(x.b-1)},
$S:0}
A.meI.prototype={
$0(){var x=this.a.gdZ()
return x.nW(x.b+1)},
$S:0}
A.ks3.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:4}
A.klr.prototype={
$2(d,e){return d+this.a.$1(e)},
$S:28}
A.klw.prototype={
$2(d,e){return Math.max(d,e.a0(C.aT,this.a,e.gb1()))},
$S:28}
A.klu.prototype={
$2(d,e){return Math.max(d,e.a0(C.au,this.a,e.gaA()))},
$S:28}
A.klv.prototype={
$1(d){return d.a0(C.bd,this.a,d.gbd())},
$S:30}
A.klt.prototype={
$1(d){return d.a0(C.ba,this.a,d.gb9())},
$S:30}
A.kls.prototype={
$1(d){return d.a0(C.aE,this.a,d.gc4()).b},
$S:30}
A.lFV.prototype={
$1(d){var x=this.a.f.gbe()
return x==null?null:x.j0()},
$S:100}
A.lFU.prototype={
$1(d){return Ab.Ab(new A.lFK(this.a),C.ae,null,C.ae,y.H)},
$S:z+13}
A.lFK.prototype={
$3(d,e,f){var x=this.a
return new B.bf(new A.lFv(x),null,x.a.c,null)},
$S:256}
A.lFv.prototype={
$2(d,e){return new H.a4(new A.lFg(this.a),null)},
$S:z+14}
A.lFg.prototype={
$2(d,e){var x=e.b>=840,w=x&&this.a.a.c.y===F.dD,v=x&&!w,u=this.a,t=u.a.c.ax
t=t==null?null:t.c.a
return Q.wn(new A.lEm(u,v),new A.lEn(),new A.lEo(u),new A.lEp(u,v,x,w),462,new A.lEq(u),t,v,y.N)},
$S:z+15}
A.lEq.prototype={
$1(d){if(d==null)this.a.a.c.cY(null)},
$S:65}
A.lEp.prototype={
$1(d){var x=this,w=x.a,v=w.gej(),u=x.b,t=x.c,s=x.d
return v.tl(u?G.C(B.a([G.R(A.ohu(w,s,t),1),I.cEv],y.p),C.k,null,C.b,C.j,0,null,null):A.ohu(w,s,t),u)},
$S:7}
A.lEn.prototype={
$1(d){return E.nAB(d,null,y.H)},
$S:z+16}
A.lEm.prototype={
$2(d,e){var x=this.a
return x.gej().t9(new H.a4(new A.lDP(e,x),null),this.b)},
$S:91}
A.lDP.prototype={
$2(d,e){var x
if(e.b<96)x=C.ai
else{x=this.a
x=new A.c3a(this.b,x,new H.aB(x,y.O))}return x},
$S:9}
A.lEo.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.b7G(C.ay,w,B.d(new D.e(u.b.b).i("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.Q===M.eb&&u.gj6().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).i("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return new A.Ik(A.p8i(AZ.pf(E.a6q(C.ay,Am.LC,B.d(new D.e(v).i("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,w),!1,!1,!1,u)),t,w,!1,1136,w)},
$S:z+17}
A.lys.prototype={
$0(){return A.ohl(this.a)},
$S:0}
A.lA6.prototype={
$1(d){return d.lv()},
$S:z+0}
A.lxY.prototype={
$0(){return A.lqp(this.a)},
$S:8}
A.lyB.prototype={
$1(d){return A.lAw(this.a,d)},
$S:z+19}
A.loh.prototype={
$2(d,e){var x=null
return E.cOi(A8.nb,B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.loi(e),!0,x)},
$S:279}
A.loi.prototype={
$1(d){return this.a.$0()},
$S:3}
A.loj.prototype={
$1(d){var x=this.a.a.c
new A.loc(d).$1(x.c)
x.V()
return null},
$S:1}
A.loc.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.lok.prototype={
$0(){return this.a.a.c.px()},
$S:0}
A.lol.prototype={
$0(){var x=this.a.a.c
new A.lob().$1(x.c)
x.V()
return null},
$S:0}
A.lob.prototype={
$1(d){return d.a=F.fy},
$S:z+0}
A.lon.prototype={
$0(){var x=this.a.a.c
new A.loa(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.loa.prototype={
$1(d){return d.d=d.d.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.loo.prototype={
$0(){var x=this.a.a.c
new A.lo9(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lo9.prototype={
$1(d){return d.e=d.e.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.lop.prototype={
$0(){var x=this.a.a.c
new A.lo8(this.b).$1(x.c)
x.V()
return null},
$S:0}
A.lo8.prototype={
$1(d){return d.f=d.f.dJ(B.bZ([this.a],y.X))},
$S:z+0}
A.loq.prototype={
$0(){return this.a},
$S:z+20}
A.lor.prototype={
$2(d,e){var x=this.a,w=x[e]
return new H.cm(A.p0F(this.b,w,e<x.length-1),new H.aB("task-frame-row-"+w.a,y.O))},
$S:z+21}
A.lnY.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=new D.e(p.a.c.b.b).i("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),n=B.a([],y.r)
for(x=J.Q(e),w=this.b,v=y.N,u=y.v;x.B();){t=x.gG()
s=p.a.c
r=B.mz(v)
r.D(0,s.d)
if(new T.lX(r,u).gag(0)===0){t=w[t]
n.push(new Y.cY(t.a,q,t.c,q,q,q,q,q,!1,!1))}else n.push(w[t])}return E.fzu(new A.lnU(p),n,o)},
$S:z+22}
A.lnU.prototype={
$2(d,e){return E.y5(Aa.o9,e.e,!1,null,new D.e(this.a.a.c.b.b).i("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"))},
$S:z+23}
A.loV.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.ml(v.a):x.d3(v)},
$S:0}
A.loW.prototype={
$0(){var x=this.a,w=this.b
return A.bsS(x,w,new A.loB(x,w,this.c))},
$S:0}
A.loB.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c.y)},
$S:0}
A.loX.prototype={
$0(){return A.oh9(this.a,this.b)},
$S:0}
A.lni.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.lnj.prototype={
$1(d){return d.y},
$S:z+2}
A.lnk.prototype={
$0(){var x=this.a,w=this.b
return A.bsS(x,w,new A.ln6(x,w,this.c))},
$S:0}
A.ln6.prototype={
$0(){return this.a.a.c.j_(this.b,!this.c)},
$S:0}
A.lnl.prototype={
$0(){return A.en2(this.a,this.b)},
$S:0}
A.lnm.prototype={
$0(){return A.oh9(this.a,this.b)},
$S:0}
A.lpN.prototype={
$2(d,e){var x=this.a
return E.a_E(E.y5(Aa.o9,e.e,!1,null,x),x)},
$S:z+25}
A.lzQ.prototype={
$0(){var x=null,w=this.a,v=w.a.c.pg(this.b),u=w.gej(),t=w.c
t.toString
u=$.aF.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.eBV(u,B.d(new D.e(t).i("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).i("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lzE(w,v))},
$S:0}
A.lzE.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pt(this.b)
x.as=w.gfv()
x.V()
return null},
$S:0}
A.lze.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=F.bi[w]
t.push(new E.a_z(new B.M(D.az(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.KD(new A.bpe(v.a,u),u),u,new A.lz5(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:174}
A.lz5.prototype={
$0(){B.ay(this.a,!1).aI(this.b.a)
return null},
$S:0}
A.lzf.prototype={
$0(){return this.a.a.c.p5(this.b,this.c)},
$S:0}
A.lDs.prototype={
$2(d,e){var x=this.a
return E.o_7(new A.lDj(x),x.a.c.gfD(),x.gkb(),x.a.c.e,y.G)},
$S:z+26}
A.lDj.prototype={
$3(d,e,f){var x=null
return B.d(this.a.a.c.gfD().w4(e,f.a),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)},
$S:z+27}
A.lwU.prototype={
$1(d){var x=null,w=this.a,v=w.giJ(),u=this.b.a
if(v===0)w=new D.e(u.c.b.b).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{v=u.c.b.b
w=new D.e(v).i("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(v).cR(w.giJ())+")"}return E.kN(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),V.Gq,!1,x,d)},
$S:45}
A.lwl.prototype={
$2(d,e){return this.a.$1(e.e)},
$S:z+28}
A.lwm.prototype={
$2(d,e){var x=this.a
return new B.r(new B.B(0,1/0,0,C.i.F(B.X(d,C.a2,y.w).w.a.b-240,240,1/0)),new B.bf(new A.lwb(x),null,x.a.c,null),null)},
$S:175}
A.lwb.prototype={
$2(d,e){var x=null,w=this.a,v=w.a.c,u=A.ogH(w,v.c,v.ghP(),!0)
w=A.ogS(w)
return G.a3(B.h(B.a([u,new B.a7(C.C,x,x,E.Ps(B.d(new D.e(v.b.b).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),w),x)],y.p),C.k,x,C.b,C.f,16,C.c),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+29}
A.ltK.prototype={
$2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=this,h=null,g="Assignee",f="Zust\xe4ndig",e="Labels"
if(B.X(d,C.a2,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?h:x.gS()
w=a0.b/(x==null?C.y:x).Z(1)>=350}else w=!1
v=a0.b
if(w)v=(v-24)/2
x=i.a
u=new D.e(x.a.c.b.b).i("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=i.b
s=t.a
r=B.a([],y.Z)
for(q=y.Y,p=0;p<3;++p){o=F.h5[p]
n=new D.e(x.a.c.b.b)
r.push(new E.Cp(o,[n.i("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.i("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.i("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=i.c
s=E.fAJ(r,u,new A.lsz(q),s,y.A)
u=new D.e(x.a.c.b.b).i("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Q)
for(m=y.V,p=0;p<3;++p){o=M.hm[p]
l=new D.e(x.a.c.b.b)
n.push(new E.Cp(o,[l.i("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.i("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.i("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.fAJ(n,u,new A.lsA(q),r,y.B)
r=new D.e(x.a.c.b.b).i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(F.bi[p].a)
l=y.N
m=A.nHX(x.a.c.gkT(),r,new A.lsB(q),m,t.d,l)
r=i.d
k=x.a
if(r){k=new D.e(k.c.b.b).i(g,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",f)
n=B.a([],n)
for(p=0;p<5;++p)n.push(F.bb[p].a)
n=A.nHX(x.a.c.gj2(),k,new A.lsC(q),n,t.e,l)}else{k=k.c.b.b
j=new D.e(k).i(g,"\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005",f)
k=new D.e(k).i("Anyone","\u0623\u064a \u0634\u062e\u0635","\u5168\u54e1","Alle")
n=B.a([],n)
for(p=0;p<5;++p)n.push(F.bb[p].a)
n=E.nAA(k,x.a.c.gj2(),j,new A.lsD(q),n,t.e,l)}l=y.n
x=x.a
t=t.f
if(r){x=x.c.b.b
l=A.nHX(new D.e(x).gkY(),new D.e(x).i(e,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",e),new A.lsE(q),F.bO,t,l)
x=l}else{x=x.c.b.b
r=new D.e(x).i(e,"\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb",e)
l=E.nAA(new D.e(x).i("Any label","\u0623\u064a \u0648\u0633\u0645","\u3059\u3079\u3066\u306e\u30e9\u30d9\u30eb","Alle Labels"),new D.e(x).gkY(),r,new A.lsF(q),F.bO,t,l)
x=l}t=y.p
return G.bh(L.L,B.a([new B.u(v,h,s,h),new B.u(v,h,u,h),new B.u(v,h,m,h),new B.u(v,h,B.h(B.a([n,x],t),C.k,h,C.b,C.j,16,C.c),h)],t),L.at,C.x,L.L,16,24,h)},
$S:z+6}
A.lsz.prototype={
$1(d){return this.a.$1(new A.lqW(d))},
$S:z+30}
A.lqW.prototype={
$1(d){return d.a=this.a},
$S:z+0}
A.lsA.prototype={
$1(d){return this.a.$1(new A.lqV(d))},
$S:z+31}
A.lqV.prototype={
$1(d){return d.b=this.a},
$S:z+0}
A.lsB.prototype={
$1(d){return this.a.$1(new A.lqU(d))},
$S:17}
A.lqU.prototype={
$1(d){return d.d=this.a},
$S:z+0}
A.lsC.prototype={
$1(d){return this.a.$1(new A.lqT(d))},
$S:17}
A.lqT.prototype={
$1(d){return d.e=this.a},
$S:z+0}
A.lsD.prototype={
$1(d){return this.a.$1(new A.lqR(d))},
$S:17}
A.lqR.prototype={
$1(d){return d.e=this.a.pv(0)},
$S:z+0}
A.lsE.prototype={
$1(d){return this.a.$1(new A.lqQ(d))},
$S:z+9}
A.lqQ.prototype={
$1(d){return d.f=this.a},
$S:z+0}
A.lsF.prototype={
$1(d){return this.a.$1(new A.lqP(d))},
$S:z+9}
A.lqP.prototype={
$1(d){return d.f=this.a.pv(0)},
$S:z+0}
A.ly6.prototype={
$0(){return A.lul(this.a)},
$S:8}
A.lvy.prototype={
$1(d){return new AU.fj(new A.lv6(this.a,this.b),null)},
$S:z+33}
A.lv6.prototype={
$2(d,e){var x=this.b
return A.ogH(this.a,x,new A.luF(e,x),!1)},
$S:162}
A.luF.prototype={
$1(d){return this.a.$1(new A.luw(d,this.b))},
$S:z+34}
A.luw.prototype={
$0(){return this.a.$1(this.b)},
$S:0}
A.lvx.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b
return B.a([E.Ps(B.d(new D.e(v).i("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lv7(w,d)),E.Bh(!1,B.d(new D.e(v).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lv8(w,this.b,d))],y.p)},
$S:192}
A.lv7.prototype={
$0(){A.ohl(this.a)
this.b.$0()},
$S:0}
A.lv8.prototype={
$0(){var x=this.a.a.c
new A.luG(this.b).$1(x.c)
x.V()
this.c.$0()},
$S:0}
A.luG.prototype={
$1(d){return d.kc(0,this.a)},
$S:z+0}
A.ms_.prototype={
$2(d,e){var x=null
return G.a3(new B.r(new B.B(0,1/0,e.d,1/0),B.O(this.a,x,x),x),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+35}
A.mAd.prototype={
$1(d){var x=null
return G.a3(this.a.$1(d),C.m,x,C.t,x,x,x,x,x,x,!1,C.w)},
$S:z+54}
A.mAc.prototype={
$1(d){return this.a.aI(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mAe.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mzI(d,u.e))
if(r==null)r=C.ay
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=G.a3(u.c.$1(d),C.m,t,C.t,t,t,t,t,t,t,!1,C.w)
w=B.a([],y.p)
v=J.cz(r)
if(v.gag(r)>1)C.d.D(w,v.kc(r,v.gag(r)-1))
w.push(E.Ps(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.mzJ(d)))
if(v.gfd(r))w.push(v.gb4(r))
return new E.DM(s,x,w,t,t)},
$S:z+3}
A.mzI.prototype={
$1(d){B.ay(this.a,!1).aI(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mzJ.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.msp.prototype={
$1(d){var x=this,w=x.b,v=x.c
if(d===!0){w=B.aT(w,x.d)
w.E(0,v)}else w=w.dJ(B.bZ([v],y.X))
return x.a.$1(w)},
$S:25}
A.lS7.prototype={
$1(d){var x=this.a.a.c
x.w=Ac.eY[d]
x.V()
return null},
$S:2}
A.lS8.prototype={
$0(){return new H.a4(new A.lRP(this.a,this.b,this.c),null)},
$S:z+10}
A.lRP.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(G.C(B.a([G.R(i,1),new B.u(280,n,A.ohM(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.ohM(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.d9(m)
x=(m==null?$.d6():m).b
m=h.c
m.toString
m=E.d9(m)
if(m==null)m=$.d6()
i=h.a.c
w=i.jl(i.at)
i=h.a.c
v=i.b.e
u=Aj.vz(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
t=(i==null?C.y:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).i("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gnu()
q=E.o_f(n,s,n,u.b,n,n,new D.e(i).q1(w,v),160,u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).i("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.x.u(m.a.w),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aP(v),n,n,n,n,n,n,n,n,n,x.e,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).pw(w,v),n,n,n,n,n,n,n,n,n,x.w,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.O(q,n,n),p],k))
else m.push(G.C(B.a([q,G.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.p3F(h,h.a.c.at))
i=A.lN2(h)
m.push(E.Bh(!1,B.d(new D.e(h.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),R.e4,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.p2T(h,l)
m=l?G.C(B.a([G.R(m,2),G.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.oZg(h)
if(m==null){m=B.a([new W.fY(A.of_(h),150,8,n),A.oeV(h)],k)
if(o!=null)m.push(o)
m.push(A.oel(h,220))}else{i=B.aM(A.of_(h),y.l)
if(o!=null)i.push(o)
m=B.a([new W.fY(i,150,8,n),new W.fY(B.a([A.oeV(h),A.oel(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lLF.prototype={
$0(){return this.a.a.c.k7(-1)},
$S:0}
A.lLG.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.d9(p)
x=(p==null?$.d6():p).b.x
p=this.b
w=B.b6(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=B3.kG(r,w,v,u==null?C.y:u)
q=q.a.c
s=new D.e(q.b.b).pD(q.at,!0)
return B.d(t<=e.b?p:C.A.kj(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:102}
A.lLH.prototype={
$0(){return this.a.a.c.k7(1)},
$S:0}
A.lL0.prototype={
$1(d){var x=this.a.a.c
x.dy.a1(0,this.b,d)
x.V()
return null},
$S:121}
A.lL_.prototype={
$1(d){return d.a[0].j(0,this.a)},
$S:95}
A.lNe.prototype={
$0(){return A.lMh(this.a)},
$S:8}
A.lME.prototype={
$1(d){return new A.aWM(this.a.a.c,this.b)},
$S:z+39}
A.lMD.prototype={
$1(d){var x=null
return B.a([E.Bh(!1,B.d(new D.e(this.b.a.c.b.b).i("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),R.e4,!1,x,new A.lMt(this.a,d))],y.p)},
$S:197}
A.lMt.prototype={
$0(){var x=this.a.gbe()
x=x==null?null:x.a.c.oZ(x.gc9())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lNo.prototype={
$0(){return A.lQY(this.a)},
$S:8}
A.lRu.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.DM(B.d(new D.e(w).i("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,B.a([E.Ps(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lR6(d)),E.Bh(!1,B.d(new D.e(w).i("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lR7(d))],y.p),x,x)},
$S:z+3}
A.lR6.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.lR7.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.lKR.prototype={
$0(){return this.boD()},
boD(){var x=0,w=B.ah(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.a9(A.mzB(new A.lKK(p,u,r),new A.lKA(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.lKA.prototype={
$1(d){var x=this,w=x.f
return new A.aY4(x.b,x.c,x.d,x.e,new A.lKj(x.a,w),null,w.l("aY4<0>"))},
$S(){return this.f.l("aY4<0>(c)")}}
A.lKj.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lKK.prototype={
$1(d){var x=null
return B.a([E.Bh(!1,B.d(new D.e(this.b.a.c.b.b).i("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lKk(this.a,d))],y.p)},
$S(){return this.c.l("U<b>(~([0?]))")}}
A.lKk.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.lQ7.prototype={
$1(d){var x=this.a
new A.lNZ(x,d).$0()
x.V()
return null},
$S:z+40}
A.lNZ.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lQ8.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).i("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).tp(d)},
$S:4}
A.lQ9.prototype={
$1(d){var x=this.a
new A.lNY(x,d).$0()
x.V()
return null},
$S:10}
A.lNY.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lQa.prototype={
$1(d){return d.c},
$S:z+41}
A.lQc.prototype={
$1(d){var x=this.a
new A.lNX(x,d).$0()
x.V()
return null},
$S:z+42}
A.lNX.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lQd.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aP(C.i.a3(d*60))},
$S:z+43}
A.lQe.prototype={
$1(d){var x=this.a
new A.lNW(x,d).$0()
x.V()
return null},
$S:10}
A.lNW.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.lQP.prototype={
$1(d){var x,w=this.a.c
w.toString
x=this.b
return E.o_g(w,new B.cI(d,!x,!1,!1,x,C.aP))},
$S:1570}
A.lQf.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=G.C(B.a([G.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),G.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.X(u,C.a2,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:48}
A.jRs.prototype={
$1(d){var x=this.a
x.n(new A.jRj(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jRj.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iXn.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc9(),p=q.f?q.ju(r):C.dH,o=r.i("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qe(q.a,q.b),m=B.V(2020,1,1,0,0,0,0),l=B.V(2040,12,31,0,0,0,0)
n=E.o_9(!0,u,p.v(0,"start"),m,u,o,l,q.gqb(),n)
l=r.i("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.q.cu(o,60)
o=C.q.a5(o,60)
o=E.nAK(!0,p.v(0,"end"),l,new A.iWV(t),u,new S.eB(m,o,0))
m=r.i("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.K)
for(x=y.z,w=0;w<3;++w){v=F.bi[w]
l.push(new E.Cp(v.a,D.az(v.b,s),x))}s=E.fAJ(l,m,new A.iWW(t),q,y.N)
q=r.i("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.i("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,o,s,E.Py(C.ap,!1,u,!0,p.v(0,"note"),u,u,m,u,u,q,u,5,2,!1,new A.iWX(t),u,u,u,!1,u,u,u,u,u)],y.p),C.k,u,C.b,C.f,16,C.c)},
$S:58}
A.iWV.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gc9()
new A.iWq(x,d).$0()
w.V()}},
$S:z+7}
A.iWq.prototype={
$0(){var x=this.b
return this.a.gc9().c=x.a*60+x.b},
$S:0}
A.iWW.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWp(x,d).$0()
w.V()
return null},
$S:1}
A.iWp.prototype={
$0(){return this.a.gc9().d=this.b},
$S:0}
A.iWX.prototype={
$1(d){var x=this.a,w=x.gc9()
new A.iWo(x,d).$0()
w.V()
return null},
$S:1}
A.iWo.prototype={
$0(){return this.a.gc9().e=this.b},
$S:0}
A.m8a.prototype={
$0(){return new H.a4(new A.m76(this.a),null)},
$S:z+10}
A.m76.prototype={
$2(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=B.S(a1,C.z)
a0=a0==null?d:a0.gS()
x=(a0==null?C.y:a0).Z(1)
a0=this.a
w=a0.a.c.gnQ()
v=y.T
u=new A.Xs(new D.e(a0.a.c.b.b).i("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),B.a([new A.m63(w,a0),new A.m64(a0,w)],v),AS.kG)
t=a0.a.c.gop()
s=new D.e(a0.a.c.b.b).i("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
r=B.a([],v)
if(t.length===0)r.push(new A.m65(a0))
for(q=H.a0(t,0,y.a5),p=J.Q(q.a),q=q.b,o=new H.a1(p,q);o.B();){n={}
m=o.c
m=m>=0?new B.v(q+m,p.gG()):B.N(B.a_())
n.a=n.b=null
n.b=m.a
n.a=m.b
r.push(new A.m66(n,a0))}r.push(new A.m68(a0))
l=new A.Xs(s,r,A5.nN)
k=a0.a.c.gn8()
s=new D.e(a0.a.c.b.b).i("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
r=B.a([],v)
if(k.length===0)r.push(new A.m69(a0))
for(q=k.length,j=0;j<k.length;k.length===q||(0,B.F)(k),++j)r.push(new A.m6a(k[j],a0))
i=new A.Xs(s,r,A5.nP)
s=new D.e(a0.a.c.b.b).i("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
v=B.a([],v)
for(j=0;j<5;++j)v.push(new A.m6b(F.bb[j],a0))
h=new A.Xs(s,v,A5.l8)
v=B.S(a1,C.z)
v=v==null?d:v.gS()
v=(v==null?C.y:v).Z(1)
s=a0.a.c.hZ(F.ec)
g=O.i_(new A.m6c(a0,v>=1.6),a0.a.c.a.f.$0(),s,y.k)
s=new A.m7z()
f=new H.cm(A.p5w(a0),a0.w)
e=new H.cm(A.p5S(a0),a0.y)
v=a0.a.c.b.b
r=$.ds()
q=new D.e(v).gcv()[B.b9(r)-1]
p=v===F.ab?"\u060c ":" \xb7 "
r=new D.e(v).fO(r)
v=a0.c
v.toString
v=E.d9(v)
if(v==null)v=$.d6()
o=a0.c
o.toString
o=E.d9(o)
if(o==null)o=$.d6()
o=B.d(q+p+r,d,d,d,d,d,d,d,d,d,v.b.x.u(o.a.w),d,d,d,d,d)
v=new D.e(a0.a.c.b.b).i("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
r=a0.c
r.toString
r=E.d9(r)
q=y.p
r=B.a([B.h(B.a([o,B.J(d,d,d,B.d(v,d,d,d,d,d,d,d,d,d,(r==null?$.d6():r).b.b,d,d,d,d,d),!1,d,d,d,d,d,!1,d,!1,d,d,!0,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,C.o,d)],q),C.v,d,C.b,C.j,4,C.c)],q)
if(a2.b>=590*x)C.d.D(r,B.a([X.ms(d,B.a([new X.fM(d,d,B.a([f,C.ai,e],q))],y.S),A4.oN,U.dO,U.he),A.p4M(a0,u,h,w.length!==0),G.C(B.a([G.R(s.$1(B.a([l,i],q)),1),G.R(g,1)],q),C.v,d,C.b,C.j,24,d,d)],q))
else C.d.D(r,B.a([f,e,B.fJ(u,a0.x,d,d),l,h,g,i],q))
return s.$1(r)},
$S:9}
A.m63.prototype={
$0(){var x=null,w=this.a,v=w.length,u=this.b,t=u.a
return B.fJ(v===0?E.vo(x,x,!1,x,B.d(new D.e(t.c.b.b).i("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x):E.o_x(new A.m4S(u),w,new A.m4T(u),t.c.gqy(),!0,y.G),M.hD,x,x)},
$S:1571}
A.m4T.prototype={
$1(d){return D.az(d.b,this.a.a.c.b.b)},
$S:z+44}
A.m4S.prototype={
$2(d,e){return A.p59(this.a,e)},
$S:z+45}
A.m64.prototype={
$0(){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).i("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).oK(new B.aX(t,new A.m4Q(),B.aN(t).l("aX<1>")).gag(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.vo(I.ftu,new A.m4R(w),!1,v,u,x)},
$S:z+4}
A.m4Q.prototype={
$1(d){return d.y},
$S:z+2}
A.m4R.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m65.prototype={
$0(){var x=null
return E.vo(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).i("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:39}
A.m66.prototype={
$0(){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.az(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.vo(new A.KD(new A.bpe(w,t),new H.aB("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).oc(q)+A.nHk(s)+s.a.c.bR(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:39}
A.m68.prototype={
$0(){var x=null,w=this.a
return E.vo(I.ftF,new A.m4P(w),!1,x,B.d(new D.e(w.a.c.b.b).i("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+4}
A.m4P.prototype={
$0(){return this.a.bq(F.fq)},
$S:0}
A.m69.prototype={
$0(){var x=null
return E.vo(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).i("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:39}
A.m6a.prototype={
$0(){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.az(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.vo(new A.KD(Ap.CB,new H.aB("today-later-lead-"+w.a,y.O)),new A.m4N(v,w),!1,B.d(new D.e(u).gcv()[B.b9(w.f)-1]+A.nHk(v)+v.a.c.bR(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+4}
A.m4N.prototype={
$0(){return this.a.d3(this.b)},
$S:0}
A.m6b.prototype={
$0(){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.az(u,q)
q=B.d(D.az(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jx(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.az(w.b,u)
break A}u=new D.e(s.a.c.b.b).i("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.vo(new A.aW_(x,new H.aB("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+4}
A.m6c.prototype={
$2(d,e){var x=this.a,w=new D.e(x.a.c.b.b).i("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),v=B.a([],y.T)
if(J.fi(x.a.c.as.a[0]))v.push(new A.m4L(x))
else v.push(new A.m4M(x,this.b,e))
return new A.Xs(w,v,null)},
$S:z+47}
A.m4L.prototype={
$0(){var x=null
return E.vo(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).i("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:39}
A.m4M.prototype={
$0(){var x,w,v,u,t,s,r,q,p,o,n=B.a([],y.D)
for(x=this.a,w=J.Q(x.a.c.as.a[0]),v=this.b,u=this.c.b;w.B();){t=w.gG()
s=x.a.c
r=s.b.b
q=t.a
s=new D.e(r).ln(t,s.bS(q[3]))
if(v)r=null
else{r=x.a.c.b.b
p=q[0]
u.toString
p=new D.e(r).mQ(p,u)
r=p}p=x.a
if(v){p=p.c.b.b
o=D.az(q[4],p)
q=q[0]
u.toString
q=o+"\n"+new D.e(p).mQ(q,u)}else{p=p.c.b.b
p=D.az(q[4],p)
q=p}n.push(new E.a6r(s,q,r,K.aBV))}return new B.n(L.b1,new E.bIS(n,B7.l6),null)},
$S:1572}
A.m7z.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lZj.prototype={
$3$level(d,e,f){var x=f?U.he:U.nq
return X.ms(null,B.a([new X.fM(null,null,B.a([d,C.ai,e],y.p))],y.S),A4.oN,U.dO,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:187}
A.m0w.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.m16.prototype={
$0(){var x=0,w=B.ah(y.H),v=this,u,t,s,r
var $async$$0=B.ai(function(d,e){if(d===1)return B.ae(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.a9(E.cw4(new A.m1I(r,t,v.c,v.d),s,!1,null,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oq(u)
t.as=s.gfv()
t.V()}return B.af(null,w)}})
return B.ag($async$$0,w)},
$S:8}
A.m1I.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.Ps(B.d(new D.e(k.a.c.b.b).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.m1v(d))],y.p),i=o.c,h=C.i.F(i,1,1.6)
i=i>1.4?3:5
x=k.a.c.b.b
w=new D.e(x).i("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=new D.e(x).i("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.F)(u),++r){q=u[r]
p=k.a.c
v.push(new E.Pt(D.az(q.b,p.b.b),new A.m1w(d,q),B.a([p.bR(q.d)],s),n,n))}return new E.DM(l,B.J(n,n,n,new B.r(new B.B(0,1/0,0,52*h*i+56),E.o_5(!0,v,x,w,n),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),j,n,n)},
$S:z+3}
A.m1v.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.m1w.prototype={
$0(){B.ay(this.a,!1).aI(this.b.a)
return null},
$S:0}
A.m_W.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ae:d.dJ(s.a)
x=new D.e(t).oC(s)
u=new D.e(u.a.c.b.b).pj(x)
t=w.e
t=w.d?t.r:t.w
return new B.ht(B.J(v,v,v,AI.cL(C.C,B.d(x,M.jz,v,v,v,v,v,v,v,v,w.c.Q.vK(t,Z.a7,44,1.1),v,C.U,v,v,v),A2.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:98}
A.m0x.prototype={
$2(d,e){var x,w,v=null,u=this.a,t=u.a.c,s=e.b
s.toString
x=t.qq(s)
A:{if(x!=null){t=x.b
s=x.a
w=C.i.F(t/s,0,1)
u=u.a.c.b.b
s=new B.n(AO.dE,B.h(B.a([E.o_v(new D.e(u).i("Time against estimate","\u0627\u0644\u0648\u0642\u062a \u0645\u0642\u0627\u0628\u0644 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u306b\u5bfe\u3059\u308b\u6642\u9593","Zeit gegen\xfcber Sch\xe4tzung"),w),B.d(new D.e(u).pG(t,s),v,v,v,v,v,v,v,v,v,this.b.w,v,v,v,v,v)],y.p),C.k,v,C.b,C.j,6,C.c),v)
u=s
break A}u=C.ai
break A}return u},
$S:118}
A.m0y.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:89}
A.m0A.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Bh(!1,B.d(new D.e(r).i("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Au.Gr,!1,Ae.i1,s.goV())
s=u.b.length===0
x=s?t:u.c
w=E.kN(B.d(new D.e(r).i("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.Go,!1,Ae.im,x)
if(u.d)v=Ad.tT(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Bh(!1,B.d(new D.e(r).i("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.Gn,!1,t,s)}s=e.d<1/0?C.aa:C.R
return B.h(B.a([new G.at(1,s,u.e,t),v],y.p),C.k,t,C.cF,C.f,12,C.c)},
$S:16}
A.m3G.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.y:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).cR(v.gjg().length)
t=new D.e(o.a.c.b.b).aP(this.b)
v=o.a.c.b.b
s=new A.clu(new D.e(v).i("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.m3w(o),Al.ws)
r=new A.clu(new D.e(v).i("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.m3x(o),Al.wt)
q=new A.esZ(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new AG.eh(G.C(B.a([G.R(s,1),G.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(G.R(q,1))
else o.push(new B.u(p,148*C.i.F(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.m3w.prototype={
$0(){return this.a.bq(F.d_)},
$S:0}
A.m3x.prototype={
$0(){return this.a.bq(F.fq)},
$S:0}
A.lZF.prototype={
$0(){var x=this.b
return this.a.a.c.j_(B.a([x.a],y.s),!x.y)},
$S:0}
A.jYi.prototype={
$1(d){return d.a===this.a.c},
$S:114}
A.kFK.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=E.d9(d)
if(p==null)p=$.d6()
x=y.p
w=B.a([],x)
for(v=H.a0(this.a.d,0,y.cq),u=J.Q(v.a),v=v.b,t=new H.a1(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gG()):B.N(B.a_())
r=B.a([],x)
if(s.a>0)r.push(I.cEw)
r.push(s.b.$0())
C.d.D(w,r)}return E.h8(q,!1,new B.n(AQ.cO,B.h(w,C.k,q,C.b,C.f,0,C.c),q),q,K.n8,q,p.r,!1,C.n,q)},
$S:z+48}
A.mhS.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iEu.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.c
if(u<=0)v=Bd.or
else{v=v.d?A3.fG:C.n
x=e.d
v=E.h8(w,!1,new B.u(14,C.i.F(x*u,14,x),w,w),w,K.Ct,w,7,!1,v,w)}return E.h8(w,!1,new B.a7(Ax.bf,w,w,v,w),w,K.rm,w,7,!1,C.n,w)},
$S:z+49}
A.mnZ.prototype={
$1(d){return new E.a6s(d,null)},
$S:z+52}
A.mnE.prototype={
$1(d){var x=null,w=this.a.a.c.b.b
return new E.DM(B.d(new D.e(w).i("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(w).i("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.a([E.Ps(B.d(new D.e(w).i("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.mn3(d)),E.kN(B.d(new D.e(w).i("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.mn4(d)),E.Bh(!1,B.d(new D.e(w).i("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.mn5(d))],y.p),x,x)},
$S:z+3}
A.mn3.prototype={
$0(){B.ay(this.a,!1).aI(null)
return null},
$S:0}
A.mn4.prototype={
$0(){B.ay(this.a,!1).aI(!1)
return null},
$S:0}
A.mn5.prototype={
$0(){B.ay(this.a,!1).aI(!0)
return null},
$S:0}
A.moC.prototype={
$0(){return this.a.bq(this.b)},
$S:0}
A.mmf.prototype={
$2(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Settings",e="Add entry",d="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",a0="\u8a18\u9332\u3092\u8ffd\u52a0",a1="Eintrag hinzuf\xfcgen",a2="maya",a3="Fieldwork Studio",a4=this.a,a5=a4.a.c
if(!a5.f){a5=a5.b.b
x=B.d(new D.e(a5).i("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
return new A.Ik(E.a6q(B.a([E.Bh(!1,B.d(new D.e(a5).i("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,!1,g,new A.mlz(a4))],y.p),I.dFT,g,x,K.tN),g,g,!0,1136,g)}a5=B.X(a6,C.a2,y.w).w.a.a
if(a5<600)a5=N.bn
else a5=a5<1024?N.cB:N.bP
w=a5===N.bn
a5=B.a([],y._)
for(x=H.a0(B.a([new B.v(a4.w,N.aG),new B.v(a4.x,N.bt),new B.v(a4.y,N.bt),new B.v(a4.z,N.aG)],y.E),0,y.a6),v=J.Q(x.a),x=x.b,u=new H.a1(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gG()):B.N(B.a_())
s=t.a
r=t.b
t=a4.a.c.b.b
a5.push(new E.a6t(r.a,new B.M(new D.e(t).gkx()[s].a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),new B.M(new D.e(t).gkx()[s].b,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),r.b))}x=a4.a.c
v=x.cy
u=B.a([],y.a)
for(q=0;q<4;++q){p=F.bJ[q]
t=p.a
o=A7.rJ[t]
A:{if(F.fq===p&&w){t=new D.e(a4.a.c.b.b).i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(F.mJ===p&&w){t=new D.e(a4.a.c.b.b).i(f,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}n=new D.e(a4.a.c.b.b)
t=[n.i("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.i("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.i("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.i(f,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t]
break A}u.push(new E.Jh(new B.c4(o,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}t=a4.a.c
o=t.r
n=t.ax
if(w)m=g
else{m=t.b.b
l=new D.e(m).i(e,d,a0,a1)
m=new D.e(m).i(e,d,a0,a1)
l=E.a_E(E.nAy(R.e4,A.lN2(a4),m),l)
m=l}l=A.lN2(a4)
k=t.b.b
l=E.Bh(!1,B.d(new D.e(k).i(e,d,a0,a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),R.e4,!1,g,l)
k=new D.e(k).i("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
t=t.bS(a2)
j=a4.a.c.bS(a2)
i=B.d(a4.a.c.bS(a2),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=a4.a.c
i=E.vo(new A.aW_(j,g),new A.mlA(a4),!1,B.d(new D.e(h.b.b).i(a3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),i,g)
switch(h.r.a){case 0:j=A.p68(a4)
break
case 1:j=A.p2y(a4)
break
case 2:j=A.p3v(a4)
break
case 3:j=A.p3h(a4)
break
default:j=g}return E.o_L(new E.b7O(u,o.a,new A.mlB(a4),new O.jG(j,g),g,!1,I.fw5,m,l,new Bg.QT(k+", "+t,g,new A.mlC(a4),i,g),n==null,g),x.gqe(),v,a5)},
$S:11}
A.mlz.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fh(F.bl)
return null},
$S:0}
A.mlB.prototype={
$1(d){return this.a.bq(F.bJ[d])},
$S:2}
A.mlC.prototype={
$0(){return this.a.bq(F.mJ)},
$S:0}
A.mlA.prototype={
$0(){return this.a.bq(F.mJ)},
$S:0}
A.kEC.prototype={
$1(d){var x=null
return new B.a7(C.aV,x,x,new B.r(new B.B(0,this.a.a.r,0,1/0),d,x),x)},
$S:24}
A.l_E.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfC(),u=v.b,t=E.nN5(u.r,u.f,C.ag),s=E.nN5(u.r,u.f,C.J),r=x
switch(u.a.a){case 0:break
case 1:r=C.ag
break
case 2:r=C.J
break}return E.nZX(r,new A.l_D(w,u),s,!1,new A.cq2(v,w.e),new B.m8(u.b.b,x,x),x,M.hU,t,"Stint")},
$S:z+53}
A.l_D.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.X(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.y}else q=new B.c6(q)
q=r.pe(!0,q)
r=this.a
x=B.aA(y.c7,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a1(0,new B.cI(C.cV,!u,!1,!1,u,C.aP),new A.l_B(r))}e.toString
return new O.hE(s,B.hI(Bj.E9(new AW.hv(x,e,t),new A.l_C(r)),q),t)},
$S:z+36}
A.l_C.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ii()},
$S:0}
A.l_B.prototype={
$0(){var x=this.a.e.gbe()
return x==null?null:x.ht()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a.installInstanceTearOff,v=a._instance_1u
var u
x(u=A.c3K.prototype,"giC","ci",8)
w(u,"gkB",0,0,null,["$1","$0"],["di","kC"],37,0,0)
v(u,"gcnq","cnr",38)
v(u=A.cg5.prototype,"gb1","b_",1)
v(u,"gaA","aS",1)
v(u,"gbd","aQ",1)
v(u,"gb9","aW",1)
v(u=A.bul.prototype,"gkb","d3",50)
x(u,"gir","ht",5)
x(u,"giy","ek",8)
x(u,"glf","ii",5)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.k,[A.c3a,A.aZG,A.aY4,A.aWM,A.Ik,A.bUF,A.cq2])
v(B.m,[A.c3K,A.es9,A.ccS,A.c3Z,A.bul,A.e7G,A.ehf])
v(B.dX,[A.iMD,A.iMF,A.iM_,A.iUq,A.iTN,A.iQc,A.iQb,A.mfj,A.meG,A.klr,A.klw,A.klu,A.lFv,A.lFg,A.lEm,A.lDP,A.loh,A.lor,A.lnY,A.lnU,A.lpN,A.lDs,A.lwl,A.lwm,A.lwb,A.ltK,A.lv6,A.ms_,A.lRP,A.lLG,A.lQd,A.lQf,A.iXn,A.m76,A.m4S,A.m6c,A.m0x,A.m0y,A.m0A,A.m3G,A.mhS,A.iEu,A.mmf,A.l_E,A.l_D])
v(B.dc,[A.iOH,A.iOI,A.iLY,A.iOd,A.iQ1,A.iQ2,A.iQ3,A.iPn,A.iPo,A.iQ4,A.iQ5,A.iQ6,A.iQ8,A.iQ9,A.iQa,A.ks3,A.klv,A.klt,A.kls,A.lFV,A.lFU,A.lFK,A.lEq,A.lEp,A.lEn,A.lEo,A.lA6,A.lyB,A.loi,A.loj,A.loc,A.lob,A.loa,A.lo9,A.lo8,A.lni,A.lnj,A.lze,A.lDj,A.lwU,A.lsz,A.lqW,A.lsA,A.lqV,A.lsB,A.lqU,A.lsC,A.lqT,A.lsD,A.lqR,A.lsE,A.lqQ,A.lsF,A.lqP,A.lvy,A.luF,A.lvx,A.luG,A.mAd,A.mAc,A.mAe,A.mzI,A.msp,A.lS7,A.lL0,A.lL_,A.lME,A.lMD,A.lRu,A.lKA,A.lKj,A.lKK,A.lQ7,A.lQ8,A.lQ9,A.lQa,A.lQc,A.lQe,A.lQP,A.jRs,A.iWV,A.iWW,A.iWX,A.m4T,A.m4Q,A.m7z,A.lZj,A.m0w,A.m1I,A.m_W,A.jYi,A.kFK,A.mnZ,A.mnE,A.mlB,A.kEC])
v(B.dW,[A.iN5,A.iNn,A.iNp,A.iLt,A.iO7,A.meE,A.meF,A.meH,A.meI,A.lys,A.lxY,A.lok,A.lol,A.lon,A.loo,A.lop,A.loq,A.loV,A.loW,A.loB,A.loX,A.lnk,A.ln6,A.lnl,A.lnm,A.lzQ,A.lzE,A.lz5,A.lzf,A.ly6,A.luw,A.lv7,A.lv8,A.mzJ,A.lS8,A.lLF,A.lLH,A.lNe,A.lMt,A.lNo,A.lR6,A.lR7,A.lKR,A.lKk,A.lNZ,A.lNY,A.lNX,A.lNW,A.jRj,A.iWq,A.iWp,A.iWo,A.m8a,A.m63,A.m64,A.m4R,A.m65,A.m66,A.m68,A.m4P,A.m69,A.m6a,A.m4N,A.m6b,A.m4L,A.m4M,A.m16,A.m1v,A.m1w,A.m3w,A.m3x,A.lZF,A.mn3,A.mn4,A.mn5,A.moC,A.mlz,A.mlC,A.mlA,A.l_C,A.l_B])
v(B.i,[A.dR8,A.KD,A.bpe,A.c9_,A.clu,A.Xs,A.esZ,A.duy,A.ehp,A.aW_])
u(A.dAi,B.dn)
u(A.WM,B.dJ)
u(A.ex7,B.I)
u(A.ex8,A.ex7)
u(A.cg5,A.ex8)
u(A.dLd,B.be)
u(A.e0Y,B.kF)
x(A.ex7,B.ax)
w(A.ex8,B.bk)})()
B.cF(b.typeUniverse,JSON.parse('{"c3a":{"k":[],"b":[]},"aZG":{"k":[],"b":[]},"WM":{"dJ":["I"],"e6":[],"f6":["I"],"eO":[]},"aY4":{"k":[],"b":[]},"aWM":{"k":[],"b":[]},"c3Z":{"m":["aWM"]},"Xs":{"i":[],"b":[]},"bul":{"m":["cq2"]},"Ik":{"k":[],"b":[]},"bUF":{"k":[],"b":[]},"cq2":{"k":[],"b":[]},"c3K":{"m":["c3a"]},"dR8":{"i":[],"b":[]},"es9":{"m":["aZG"]},"dAi":{"dn":[],"aV":[],"b":[]},"cg5":{"bk":["I","WM"],"I":[],"ax":["I","WM"],"P":[],"aY":[],"ax.1":"WM","bk.1":"WM","bk.0":"I","ax.0":"I"},"ccS":{"m":["aY4<1>"]},"KD":{"i":[],"b":[]},"bpe":{"i":[],"b":[]},"dLd":{"be":[],"aV":[],"b":[]},"e0Y":{"I":[],"bK":["I"],"P":[],"aY":[]},"c9_":{"i":[],"b":[]},"clu":{"i":[],"b":[]},"esZ":{"i":[],"b":[]},"duy":{"i":[],"b":[]},"e7G":{"m":["Ik"]},"ehp":{"i":[],"b":[]},"aW_":{"i":[],"b":[]},"ehf":{"m":["bUF"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eY"),g:x("B"),k:x("aZ"),I:x("e8"),z:x("Cp<l>"),V:x("Cp<e2>"),Y:x("Cp<e0>"),W:x("DO<er>"),U:x("DO<ep>"),J:x("o<fN>"),d:x("o<f>"),P:x("o<a6m>"),e:x("o<Pt>"),j:x("o<U7>"),m:x("o<Pu>"),a:x("o<Jh>"),q:x("o<awK>"),K:x("o<Cp<l>>"),Q:x("o<Cp<e2>>"),Z:x("o<Cp<e0>>"),o:x("o<U9>"),D:x("o<a6r>"),i:x("o<DO<er>>"),b:x("o<DO<ep>>"),_:x("o<a6t>"),R:x("o<fy>"),r:x("o<cY>"),C:x("o<eo>"),E:x("o<+(dR<m<k>>,jF)>"),f:x("o<+(t,t)>"),F:x("o<j4>"),s:x("o<l>"),S:x("o<fM>"),p:x("o<b>"),c:x("o<t?>"),T:x("o<b()>"),n:x("dA"),u:x("aq<fr>"),cl:x("aq<m<k>>"),c1:x("aq<c3Z>"),t:x("aq<bul>"),w:x("eZ"),aw:x("er"),a6:x("+(dR<m<k>>,jF)"),a5:x("+date,end,id,note,project,start(aZ,x,l,+(l,l,l,l),l,x)"),x:x("I"),c7:x("hd"),aa:x("ef"),N:x("l"),G:x("by"),b9:x("ep"),B:x("e2"),A:x("e0"),v:x("lX<l>"),O:x("aB<l>"),l:x("b"),as:x("aE<D?>"),cq:x("b()"),L:x("WM"),y:x("y"),cb:x("t"),bL:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.cEv=new E.awG(C.w,1,0,0,null)
I.aBU=new E.awG(C.x,1,0,0,null)
I.cEw=new E.awG(C.x,1,12,12,null)
I.cEM=new E.awL(null,56,10,null)
I.dEQ=new B.c4(V.Gj,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dxf=new B.j(57677,"Lucide","lucide_icons_flutter",!1)
I.dEY=new B.c4(I.dxf,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dFc=new B.c4(At.Gl,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dFq=new B.c4(B8.vm,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dih=new B.j(57614,"Lucide","lucide_icons_flutter",!1)
I.dFT=new B.c4(I.dih,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.eZ2=new B.u(null,96,null,null)
I.f_S=new A6.lB(I.eZ2,null)
I.ftg=new A.c9_(!0,10,AP.l7)
I.ftm=new A.KD(AC.xw,null)
I.ftu=new A.KD(An.vr,AT.p5)
I.ftF=new A.KD(Ao.vp,null)
I.fw5=new A.ehp(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pKB","oE1",()=>{var w,v,u,t,s=B.a([],B.L("o<e4>"))
for(w=K.aSj.gi0(),w=w.gaM(w);w.B();){v=w.gG()
u=v.a
v=v.b
t=A.ow3(E.nLL(u,C.ag))
s.push(Bb.aEr(A.ow3(E.nLL(u,C.J)),u,v.a,t))}return s})
x($,"pLi","oEq",()=>$.oE1())
x($,"pIE","oCL",()=>{var w,v,u,t,s=B.a([],B.L("o<p0>"))
for(w=$.oEq(),v=w.length,u=0;u<w.length;w.length===v||(0,B.F)(w),++u){t=w[u]
s.push(O.wB(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["EuOiGRP+AnLvgVNqAoUGLz7Tnrk="]=a.current})($__dart_deferred_initializers__);