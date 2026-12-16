((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ad,Ae,Af,Ag,A2,A3,G,S,Ah,Ai,U,Aj,Ak,Al,Am,An,A4,Ao,Ap,V,Aq,W,Ar,As,A={
nei(d,e,f,g,h,i){return new E.a_E(h,e,f,d,g,!0,i,null)},
d_w:function d_w(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
hmX:function hmX(d,e){this.a=d
this.b=e},
hmW:function hmW(d){this.a=d},
nN3(d){var x,w,v,u,t,s=null,r=Q.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=B.d(new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
r=B.d(new D.e(r).aW(q),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=new D.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aW(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=N.dS
break A}t=N.eR
break A}r=A.nei(u,x,v?s:B.d(new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),t,r,w)
x=d.a.c.b.b
w=B.d(new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
x=B.d(new D.e(x).aW(o),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
u=new D.e(d.a.c.b.b).mF(o)
return B.a([r,A.nei(s,w,B.d(new D.e(d.a.c.b.b).pX(n),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s,x,u)],y.M)},
ovA(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=B.d(new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(w).pg(x.gpy(),t),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=A.nei(u,v,B.d(new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,x,u)
break A}return x},
nMK(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wc(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gl9()
r=E.nGG(t.b,60,0,t.a,p,Q.wd(s),r,t.c)
return B.h(B.a([E.a_D(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.bed(r,!1,x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nMy(d,e){var x,w,v,u,t,s=null,r="Estimate and actual time",q="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",p="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",o="Gesch\xe4tzte und tats\xe4chliche Zeit",n=d.a.c.b.b,m=new D.e(n).j(r,q,p,o)
n=new D.e(n).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
x=d.c
x.toString
x=E.cR(x)
n=B.d(n,s,s,s,s,s,s,s,s,s,(x==null?$.cP():x).b.w,s,s,s,s,s)
x=d.a.c
w=new D.e(x.b.b).j(r,q,p,o)
x=Q.wa(x)
v=d.a.c
u=new D.e(v.b.b).gl9()
v=Q.wb(v)
t=y.p
u=B.h(B.a([n,E.nGP(new D.e(d.a.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen."),new A.keZ(d),e,w,v,x,u)],t),C.k,s,C.b,C.j,12,C.c)
return B.h(B.a([E.a_D(B.d(m,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)),E.bed(u,!1,s,s,s,s)],t),C.k,s,C.b,C.j,0,C.c)},
oyQ(d){var x=null
return AV.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.lkC(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lkN(d),y.H)},
oyk(d){return new A.ldS(d)},
nOB(d){var x
d.e.fJ(K.ds)
x=d.a.c
new A.lfl().$1(x.c)
x.W()},
oyD(d){var x,w,v,u,t,s,r,q,p,o=null,n="Search tasks",m="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",l="Aufgaben durchsuchen",k=d.a.c,j=k.c,i=k.gjo(),h=J.hg(d.a.c.z.a[3])&&j.gne()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.beb(B.a([E.TW(E.u1(B.b6(AS.qb,o,o,o,o,o,o,o,o,o,o,o,o,o),k.gdU(),o,x),x),d.giB()],v),o,w)
t=new A.lgL()
w=d.a.c.b.b
x=new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l)
x=B.J(o,o,o,E.nGQ(d.e,new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l),new A.lh_(d)),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,x,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o)
w=A.oy4(d)
k=j.gj_()
s=d.a
if(k===0)k=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{k=s.c.b.b
k=new D.e(k).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(k).dI(j.gj_())+")"}w=E.kb(B.d(k,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,U.G0,!1,o,w,!1)
k=d.a.c
s=k.e
r=B.b6(s?S.es:Ak.tw,o,o,o,o,o,o,o,o,o,o,o,o,o)
k=k.b.b
k=B.a([x,A5.tq(w,o,o,8,E.kb(B.d(s?new D.e(k).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(k).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,r,!1,o,new A.lh0(d),!1),8)],v)
if(j.gj_()>0){x=B.a([],v)
w=j.a
if(w!==L.fl)x.push(t.$2(new D.e(d.a.c.b.b).tk(w),new A.lh1(d)))
for(w=j.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c4(s),new A.lh2(d,s)))}for(w=j.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cW(s),new A.lh3(d,s)))}k.push(A9.i3(x,K.av,8,8))}if(d.a.c.e)k.push(A.oxf(d))
x=d.a
if(h){w=B.b6(Al.ze,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=A.oyk(d)
p=E.a7b(B.a([E.kb(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,!1,o,q,!1)],v),w,r,M.DC,s)}else{w=B.b6(U.FU,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=E.a7b(C.aC,w,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),M.DC,s)}x=d.a.c
if(x.y!==L.ep){k=B.aL(k,y.l)
k.push(d.jR(new A.lh4(p)))
return E.neg(A.aKs(B.h(k,C.k,o,C.b,C.j,16,C.c),o,o,!0,u),x.gdU())}k=B.aL(k,y.l)
w=i.length
if(w===0)k.push(p)
else k.push(E.a_D(B.d(new D.e(d.a.c.b.b).oi(w),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))
return E.neg(A.aKs(B2.t7(0,o,C.m,o,C.u,o,K.h5,o,o,o,!1,o,C.x,!1,B.a([new B9.ob(B.h(k,C.k,o,C.b,C.j,16,C.c),o),Ba.Je(new A.lh5(i,d),i.length,o),Bb.a08],v)),o,o,!1,u),x.gdU())},
oxf(d){var x,w,v,u,t,s,r,q,p,o=null,n=y.N,m=A.nO7(d,V.fI(d.a.c.d,n)),l=d.a.c
l=B.J(o,o,o,E.nek(B.d(new D.e(l.b.b).om(V.fI(l.d,n).a.a),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),M.a07),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,!0,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o)
x=d.a.c
w=new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen")
v=y.p
w=F.bc(K.K,B.a([l,E.TW(E.u1(B.b6(A7.lF,o,o,o,o,o,o,o,o,o,o,o,o,o),x.gol(),o,w),w)],v),K.ax,C.y,K.K,8,8,o)
x=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
l=B.a([],v)
for(u=m.length,t=y.aF,s=0;s<m.length;m.length===u||(0,B.H)(m),++s){r=m[s]
q=d.a.c
p=B.my(n)
p.D(0,q.d)
q=new V.lE(p,t).gaf(0)===0?o:r.b
l.push(new E.DA(M.O8,q,new B.N(r.a,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),r.c,r.e,!1,!1,!1,o,o))}return B.h(B.a([w,E.nH_(l,new A.l7L(d,m),x)],v),C.k,o,C.b,C.j,8,C.c)},
oxs(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=V.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hj(new A.bhA(x,q),q):new A.aSS(o.cW(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===H.ao?"\u060c ":" \xb7 "
t=E.w8(new B.a6(!0,o,q),new A.l8t(d,e),x,!1,B.d(m+u+new D.e(v).hH(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q)
o=d.a.c
if(o.e)t=new B.cU(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.nGU(t,B.a([new E.Pq(m,new A.l8B(d,n,e),!1),new E.Pq(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.l8C(d,n),!0)],y.u))
r=d.a.c.e?s:F.C(B.a([F.R(s,1),new B.n(AR.mh,A.oxD(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q)
if(!f)return r
return B.h(B.a([r,I.eVs],y.p),C.k,q,C.b,C.f,0,C.c)},
nO7(d,e){var x,w,v,u,t=null,s=e.gf6(e)&&J.n8(d.a.c.z.a[3],new A.l71(e)).cJ(0,new A.l72()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b6(s?Aj.L2:S.cW,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.H7(x,new A.l73(d,e,s),u,!1),new E.H7(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.l7e(d,e),B.b6(B4.v3,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.H7(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.l7p(d,e),B.b6(AQ.nj,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.h)},
oxD(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===H.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.nea(new A.l8Y(t+s+f),A.nO7(d,e),u)},
bpv(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpv=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$bpv)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpv,w)},
nOp(d,e){return A.bpv(d,e,new A.lf6(d,e))},
eiC(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$eiC=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.m9Z(null,new A.lez(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eiC)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpv(d,e,new A.leK(d,e,u)),$async$eiC)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$eiC,w)},
l9s(d){return A.oxO(d)},
oxO(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$l9s=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.m9Z(new A.lc_(u,d),new A.lca(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l9s)
case 2:return B.ap(null,w)}})
return B.aq($async$l9s,w)},
oy4(d){return new A.ldz(d)},
oEI(d){return new G.a5(new A.m2J(d),null)},
m9Z(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.maJ(x,i))
return E.nms(e,g,v==null?C.aC:v,w,i)}return E.bsy(u,new A.maU(d,h,e,f,i),g,i)},
lqa(d,e,f){var x,w,v,u,t=null,s=E.a_D(B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.Q),w=J.O(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.beo(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
ozP(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.d)
for(x=y.bi,w=0;w<2;++w){v=AB.eL[w]
u=new D.e(d.a.c.b.b)
n.push(new E.to(v,[u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],x))}t=E.nej(q.gV4(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.beb(B.a([d.giB()],y.p),s,q)
return A.aKs(d.jR(new A.lwD(t,d,p)),s,1136,!0,q)},
nP4(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qf(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.TW(E.u1(B.b6(AW.r9,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lqn(d),v,x),x)
w=F.R(B.J(v,v,v,new B.a6(!0,new G.a5(new A.lqo(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.C(B.a([x,w,E.TW(E.u1(B.b6(AX.r8,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lqp(d),v,u),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oze(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=a4.c
a3.toString
a3=E.cR(a3)
if(a3==null)a3=$.cP()
x=a4.a.c
w=x.Q
v=x.ml(w)
x=a4.c
x.toString
x=B.S(x,C.z)
x=x==null?a2:x.gR()
u=(x==null?C.w:x).Z(1)>=1.6
if(v.length===0)return E.a7b(C.aC,Ap.tx,a2,M.DC,B.d(new D.e(a4.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2))
x=a4.a.c.pt(w,a5)
t=y.p
s=B.a([],t)
for(r=a4.a.c.nj(w),q=r.length,p=y.R,a3=a3.a.x,o=0;o<r.length;r.length===q||(0,B.H)(r),++o){n=r[o]
m=new D.e(a4.a.c.b.b).ni(n)
if(u)l="\n"
else l=a4.a.c.b.b===H.ao?"\u060c ":" \xb7 "
k=a4.a.c
k=new D.e(k.b.b).aW(k.hq(w)[B.b5(n)-1])
l=B.a([new B.bP(l+k,a2,a2,C.a2,a2,a2,a2,a2,a2,a2,new B.aD(!0,a3,a2,a2,a2,a2,a2,C.aF,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2))],p)
k=B.a([],t)
for(j=C.d.gaO(v),i=new B.mb(j,new A.lpI(n));i.B();){h=j.gF().a
g=h[4]
f=a4.a.c.b.b
e=D.aW(h[3],f)
f=new D.e(f).fN(h[5])
d=new D.e(a4.a.c.b.b).fN(h[1])
a0=a4.a.c
a1=a0.b.b===H.ao?"\u060c ":" \xb7 "
k.push(new E.Pn(new B.N(e,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),new B.N(f+"\u2013"+d+a1+a0.c4(h[4]),a2,a2,a2,a2,a2,a2,a2,a2,a2,2,a2,a2,a2,a2,a2,a2),new A.Hj(new A.blY(g,a2),a2),a2,new D.e(a4.a.c.b.b).aW(h[1]-h[5]),a2,!1,a2,a2))}s.push(new E.a76(n,new B.N(a2,new B.bP(m,l,a2,C.a2,a2,a2,a2,a2,a2,a2,a2),a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2),B.h(k,C.k,a2,C.b,C.j,0,C.c),!1,a2,a2))}return E.nGu(s,x,B5.dF,!0,new A.lpT(a4,w),y.k)},
oA2(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.av(a0),B.aF(a0)+x,0,0,0,0)
w=d.a.c.hq(a0)
v=y.s
u=B.a([],v)
for(f=G.a_(e,0,f),t=J.O(f.a),f=f.b,s=new G.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcr()[B.b5(r.b)-1]+" "+new D.e(q).aW(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gR()
f=(f==null?C.w:f).Z(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aC(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===H.ao?H.cd[B.b5(o)-1]:new D.e(u).gcr()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.O(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Z())
r.push(new R.cF(l.a,l.b/60))}u=B.a([new R.dd(u,r)],y.c)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,E.nGw(v,180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lqV(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lqV=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.K)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.m9Z(new A.lrl(u,d),new A.lrw(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lqV)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n2E(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$lqV,w)},
lrK(d){return new A.lrS(d)},
ozq(d){return new A.ls5(d)},
lvF(d){var x=0,w=B.ar(y.H),v
var $async$lvF=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.bsy(null,new A.lwb(d),v,y.y),$async$lvF)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fd(H.bj)}return B.ap(null,w)}})
return B.aq($async$lvF,w)},
loP(d,e,f,g,h,i,j){return new A.lpy(e,f,i,d,h,g,j)},
ozB(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.cR(i)
if(i==null)i=$.cP()
x=y.Y
w=A.lqa(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.luY(d),new A.lv8(d,i.a.CW)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.loP(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gD2(),new A.lvj(j),L.iw,j.a,y.V)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lqa(d,v,B.a([u,A.loP(d,t,new A.ltp(d),new A.ltA(j),Bc.xn,s,y.i),A.loP(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.ltL(),new A.ltW(j),H.i7,j.b,y.aa),A.loP(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.lu_(d),new A.lu0(j),Bd.GQ,j.c,y.y)],x))
i=d.a.c.b.b
s=E.a_D(B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=new D.e(i).gn4()
v=y.p
q=B.h(B.a([s,E.nGO(n,5,60,5,new A.lu1(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),t/60,u)],v),C.k,n,C.b,C.j,0,C.c)
u=new A.lvz(P.et())
p=A.lqa(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.lu2(d,u),new A.lu3(d,u)],x))
o=A.lqa(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.lu4(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.aKs(new G.a5(new A.lu6(w,q,o,r,p,d),n),n,1136,!0,E.beb(B.a([d.giB()],v),n,x))},
ngL(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===H.ao?"\u060c ":" \xb7 "
return x},
eky(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
oCL(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.beb(B.a([E.TW(E.u1(B.b6(AN.ow,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gip(),x,w),w),new G.co(d.giB(),d.z)],y.p),x,v)
return A.aKs(d.jR(new A.lMA(d)),x,1136,!0,v)},
oBa(d,e,f,g){var x=null,w=new A.lDZ()
return B.h(B.a([w.$2(E.a_D(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.a_D(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))),w.$3$level(B.iy(e.xl(),d.x,x,x),f.xl(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oBQ(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=d.a.c,k=l.z.a[4],j=l.jk("maya")
l=k==null
x=!l&&j!=null
w=d.a.c.gj6()
v=B.aM(w).l("aU<1>")
u=B.aL(new B.aU(w,new A.lGg(k),v),v.l("b7.E"))
w=d.c
w.toString
w=E.cR(w)
t=(w==null?$.cP():w).a
w=d.c
w.toString
w=E.cR(w)
s=(w==null?$.cP():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?m:w.gR()
q=(w==null?C.w:w).Z(1)
w=new A.lFo(d,k,s,x,t)
v=C.i.G(q,1,1.35)
p=d.a
p=x?new D.e(p.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(p.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
o=x?t.w:t.x
n=y.p
o=F.C(B.a([new A.c4l(x,10*v,AF.ny),new F.au(1,C.R,B.d(p,AH.m7,m,m,m,m,m,m,m,m,s.f.u(o),m,m,m,m,m),m)],n),C.h,m,C.b,C.j,8,m,m)
v=d.a
if(x){v=v.c.b.b
v=D.aW(j.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
p=x?t.w:t.x
p=B.a([o,B.d(v,L.jg,m,m,m,m,m,m,m,m,s.c.u(p),m,m,m,m,m)],n)
if(x)p.push(B.d(d.a.c.c4(j.d)+A.ngL(d)+new D.e(d.a.c.b.b).on(k.a),m,m,m,m,m,m,m,m,m,s.w,m,m,m,m,m))
else{if(r!=null){v=r.a
v=v[1]===H.lc&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
p.push(B.d(new D.e(v.b.b).l3(r,v.cW(r.a[3])),m,m,m,m,m,m,m,m,m,s.w,m,m,m,m,m))}else if(u.length===0)p.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),m,m,m,m,m,m,m,m,m,s.w,m,m,m,m,m))}v=B.h(p,C.k,m,C.b,C.j,4,C.c)
p=d.a
if(l)l=w.$1(p.c.a.e.$0())
else{l=p.c.jw(C.eI)
l=O.lm(new A.lGh(w),d.a.c.a.e.$0(),l,y.k)}return new G.a5(new A.lGi(d,u,new A.lGl(x,d,q,u),x,E.bed(B.h(B.a([v,l],n),C.k,m,C.cU,C.j,8,C.c),!0,AE.lb,m,m,m)),L.iL)},
oCd(d){var x=$.dl(),w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
return new G.a5(new A.lIR(d,d.a.c.jb(w),d.a.c.hq(w)),null)},
oBp(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.c4(e.d)
v=D.aW(e.b,d.a.c.b.b)
q=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.cR(t)
t=B.dj(r,r,(t==null?$.cP():t).a.x,r,C.ki,r,r,r,r,r,r,r,r,r,r,r,r,!0,r,r,r,r,r,r,r,r)}else t=r
t=B.d(v,r,r,r,r,r,r,r,r,r,t,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
p=p===x?B.J(r,r,r,I.fng,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cU(B.J(r,r,u,E.w8(new B.a6(!0,new A.Hj(new A.bhA(u,r),new G.aw("today-plan-lead-"+x,q)),r),new A.lEg(d,e),!1,r,s,t,p,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.aw("plan-"+x,q))},
mXZ(d){var x=0,w=B.ar(y.l),v
var $async$mXZ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o3W(),$async$mXZ)
case 3:v=new A.bQP(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mXZ,w)},
nj9(d){return As.zF(new A.mbl(d),C.ac,null,C.ac,y.H)},
bZQ:function bZQ(d,e,f){this.c=d
this.d=e
this.a=f},
c_6:function c_6(){var _=this
_.e=_.d=$
_.c=_.a=null},
iDU:function iDU(d){this.a=d},
iDV:function iDV(d){this.a=d},
iEt:function iEt(d){this.a=d},
iEu:function iEu(d){this.a=d},
iJo:function iJo(d){this.a=d},
iIK:function iIK(d,e){this.a=d
this.b=e},
iJ8:function iJ8(){},
iHt:function iHt(d){this.a=d},
iHj:function iHj(d,e){this.a=d
this.b=e},
iHk:function iHk(d,e){this.a=d
this.b=e},
iHs:function iHs(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iEL:function iEL(d,e){this.a=d
this.b=e},
iEW:function iEW(d,e){this.a=d
this.b=e},
iHl:function iHl(d,e){this.a=d
this.b=e},
iHm:function iHm(d,e){this.a=d
this.b=e},
iHn:function iHn(d,e,f){this.a=d
this.b=e
this.c=f},
iEZ:function iEZ(d,e){this.a=d
this.b=e},
iF_:function iF_(){},
iF0:function iF0(d,e){this.a=d
this.b=e},
iF1:function iF1(d,e){this.a=d
this.b=e},
iHo:function iHo(d,e){this.a=d
this.b=e},
iHq:function iHq(d,e){this.a=d
this.b=e},
iHr:function iHr(d){this.a=d},
bXb:function bXb(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.r=g
_.a=h},
iht:function iht(d,e){this.a=d
this.b=e},
ihz:function ihz(d,e){this.a=d
this.b=e},
ihm:function ihm(d,e){this.a=d
this.b=e},
ihi:function ihi(d,e){this.a=d
this.b=e},
ihe:function ihe(d,e){this.a=d
this.b=e},
ih3:function ih3(d,e){this.a=d
this.b=e},
igQ:function igQ(d,e){this.a=d
this.b=e},
ih4:function ih4(d,e,f){this.a=d
this.b=e
this.c=f},
igO:function igO(d){this.a=d},
igP:function igP(d,e){this.a=d
this.b=e},
keZ:function keZ(d){this.a=d},
lkN:function lkN(d){this.a=d},
lkC:function lkC(d){this.a=d},
lkm:function lkm(d){this.a=d},
lk7:function lk7(d){this.a=d},
ljL:function ljL(d){this.a=d},
ljI:function ljI(d){this.a=d},
ljH:function ljH(d,e){this.a=d
this.b=e},
ljr:function ljr(){},
ljg:function ljg(d,e){this.a=d
this.b=e},
liw:function liw(d,e){this.a=d
this.b=e},
ljC:function ljC(d){this.a=d},
ldS:function ldS(d){this.a=d},
lfl:function lfl(){},
lgL:function lgL(){},
lgQ:function lgQ(d){this.a=d},
lh_:function lh_(d){this.a=d},
lfI:function lfI(d){this.a=d},
lh0:function lh0(d){this.a=d},
lh1:function lh1(d){this.a=d},
lfH:function lfH(){},
lh2:function lh2(d,e){this.a=d
this.b=e},
lgK:function lgK(d){this.a=d},
lh3:function lh3(d,e){this.a=d
this.b=e},
lgJ:function lgJ(d){this.a=d},
lh4:function lh4(d){this.a=d},
lh5:function lh5(d,e){this.a=d
this.b=e},
l7L:function l7L(d,e){this.a=d
this.b=e},
l7H:function l7H(d){this.a=d},
l8t:function l8t(d,e){this.a=d
this.b=e},
l8B:function l8B(d,e,f){this.a=d
this.b=e
this.c=f},
l7W:function l7W(d,e,f){this.a=d
this.b=e
this.c=f},
l8C:function l8C(d,e){this.a=d
this.b=e},
l71:function l71(d){this.a=d},
l72:function l72(){},
l73:function l73(d,e,f){this.a=d
this.b=e
this.c=f},
l6U:function l6U(d,e,f){this.a=d
this.b=e
this.c=f},
l7e:function l7e(d,e){this.a=d
this.b=e},
l7p:function l7p(d,e){this.a=d
this.b=e},
l8Y:function l8Y(d){this.a=d},
lf6:function lf6(d,e){this.a=d
this.b=e},
leV:function leV(d,e){this.a=d
this.b=e},
lez:function lez(d){this.a=d},
lem:function lem(d,e){this.a=d
this.b=e},
leK:function leK(d,e,f){this.a=d
this.b=e
this.c=f},
ldz:function ldz(d){this.a=d},
lca:function lca(d,e){this.a=d
this.b=e},
lbE:function lbE(d,e){this.a=d
this.b=e},
lbn:function lbn(d,e,f){this.a=d
this.b=e
this.c=f},
laO:function laO(d,e){this.a=d
this.b=e},
l9P:function l9P(d,e){this.a=d
this.b=e},
laP:function laP(d,e){this.a=d
this.b=e},
l9E:function l9E(d,e){this.a=d
this.b=e},
laQ:function laQ(d,e){this.a=d
this.b=e},
l9D:function l9D(d,e){this.a=d
this.b=e},
laR:function laR(d,e){this.a=d
this.b=e},
l9C:function l9C(d,e){this.a=d
this.b=e},
lc_:function lc_(d,e){this.a=d
this.b=e},
lbP:function lbP(d,e){this.a=d
this.b=e},
lbS:function lbS(d,e,f){this.a=d
this.b=e
this.c=f},
lbo:function lbo(d){this.a=d},
m2J:function m2J(d){this.a=d},
maJ:function maJ(d,e){this.a=d
this.b=e},
maU:function maU(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
ma6:function ma6(d,e){this.a=d
this.b=e},
mah:function mah(d){this.a=d},
lwD:function lwD(d,e,f){this.a=d
this.b=e
this.c=f},
lwn:function lwn(d,e,f){this.a=d
this.b=e
this.c=f},
lqn:function lqn(d){this.a=d},
lqo:function lqo(d,e){this.a=d
this.b=e},
lqp:function lqp(d){this.a=d},
lpT:function lpT(d,e){this.a=d
this.b=e},
lpI:function lpI(d){this.a=d},
lrS:function lrS(d){this.a=d},
lrw:function lrw(d,e){this.a=d
this.b=e},
lrl:function lrl(d,e){this.a=d
this.b=e},
lr8:function lr8(d,e){this.a=d
this.b=e},
ls5:function ls5(d){this.a=d},
lwb:function lwb(d){this.a=d},
lvR:function lvR(d){this.a=d},
lw1:function lw1(d){this.a=d},
lpy:function lpy(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lpl:function lpl(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lpb:function lpb(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
loU:function loU(d,e){this.a=d
this.b=e},
lp3:function lp3(d,e,f){this.a=d
this.b=e
this.c=f},
loV:function loV(d,e){this.a=d
this.b=e},
luY:function luY(d){this.a=d},
lv8:function lv8(d,e){this.a=d
this.b=e},
lvj:function lvj(d){this.a=d},
ltj:function ltj(d,e){this.a=d
this.b=e},
ltp:function ltp(d){this.a=d},
ltA:function ltA(d){this.a=d},
ltb:function ltb(d,e){this.a=d
this.b=e},
ltL:function ltL(){},
ltW:function ltW(d){this.a=d},
lt0:function lt0(d,e){this.a=d
this.b=e},
lu_:function lu_(d){this.a=d},
lu0:function lu0(d){this.a=d},
lsQ:function lsQ(d,e){this.a=d
this.b=e},
lu1:function lu1(d){this.a=d},
lsF:function lsF(d,e){this.a=d
this.b=e},
lvz:function lvz(d){this.a=d},
lu2:function lu2(d,e){this.a=d
this.b=e},
lu3:function lu3(d,e){this.a=d
this.b=e},
lu4:function lu4(d){this.a=d},
lu6:function lu6(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aUW:function aUW(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c89:function c89(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jFh:function jFh(d){this.a=d},
jF8:function jF8(d,e){this.a=d
this.b=e},
aTC:function aTC(d,e){this.c=d
this.a=e},
c_n:function c_n(){this.d=$
this.c=this.a=null},
iMb:function iMb(d){this.a=d},
iLR:function iLR(d){this.a=d},
iLy:function iLy(d,e){this.a=d
this.b=e},
iM1:function iM1(d){this.a=d},
iLv:function iLv(d,e){this.a=d
this.b=e},
iM4:function iM4(d){this.a=d},
iLk:function iLk(d,e){this.a=d
this.b=e},
lMA:function lMA(d){this.a=d},
lLN:function lLN(d){this.a=d},
lKJ:function lKJ(d){this.a=d},
lKU:function lKU(d,e){this.a=d
this.b=e},
lL4:function lL4(d,e){this.a=d
this.b=e},
lK3:function lK3(){},
lK4:function lK4(d){this.a=d},
lLf:function lLf(d){this.a=d},
lLq:function lLq(d,e){this.a=d
this.b=e},
lLB:function lLB(d){this.a=d},
lJU:function lJU(d){this.a=d},
lKd:function lKd(d){this.a=d},
lKe:function lKe(d,e){this.a=d
this.b=e},
lJJ:function lJJ(d,e){this.a=d
this.b=e},
lKf:function lKf(d,e){this.a=d
this.b=e},
lKg:function lKg(d,e,f){this.a=d
this.b=e
this.c=f},
lJH:function lJH(d){this.a=d},
lJI:function lJI(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lMe:function lMe(){},
lDZ:function lDZ(){},
lGg:function lGg(d){this.a=d},
lGl:function lGl(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGX:function lGX(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGy:function lGy(d){this.a=d},
lGz:function lGz(d,e){this.a=d
this.b=e},
lFo:function lFo(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lGh:function lGh(d){this.a=d},
lGi:function lGi(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIR:function lIR(d,e,f){this.a=d
this.b=e
this.c=f},
lIv:function lIv(d){this.a=d},
lIw:function lIw(d){this.a=d},
lEg:function lEg(d,e){this.a=d
this.b=e},
Hj:function Hj(d,e){this.c=d
this.a=e},
blY:function blY(d,e){this.c=d
this.a=e},
jM8:function jM8(d){this.a=d},
c4l:function c4l(d,e,f){this.c=d
this.d=e
this.a=f},
cgG:function cgG(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
VE:function VE(d,e,f){this.c=d
this.e=e
this.a=f},
eoc:function eoc(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lTZ:function lTZ(){},
dqT:function dqT(d,e,f){this.c=d
this.d=e
this.a=f},
iwn:function iwn(d,e,f){this.a=d
this.b=e
this.c=f},
br3:function br3(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZI:function lZI(){},
lZn:function lZn(d){this.a=d},
lZd:function lZd(d){this.a=d},
lZh:function lZh(d){this.a=d},
lZi:function lZi(d){this.a=d},
m_k:function m_k(d,e){this.a=d
this.b=e},
lXZ:function lXZ(d){this.a=d},
lXS:function lXS(d){this.a=d},
lXU:function lXU(d){this.a=d},
lXV:function lXV(d,e){this.a=d
this.b=e},
lWQ:function lWQ(d){this.a=d},
edj:function edj(d){this.a=d},
aSS:function aSS(d,e){this.d=d
this.a=e},
d5Z:function d5Z(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
hCG:function hCG(d){this.a=d},
bhA:function bhA(d,e){this.c=d
this.a=e},
ejS:function ejS(d,e){this.b=d
this.a=e},
bWl:function bWl(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
i14:function i14(d){this.a=d},
dw2:function dw2(d,e){this.c=d
this.a=e},
bQP:function bQP(d,e){this.c=d
this.a=e},
edq:function edq(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kO1:function kO1(d){this.a=d},
kO2:function kO2(d){this.a=d},
kO3:function kO3(d){this.a=d},
kO_:function kO_(d){this.a=d},
kO0:function kO0(d){this.a=d},
kNZ:function kNZ(d,e){this.a=d
this.b=e},
kNY:function kNY(d){this.a=d},
kNX:function kNX(d){this.a=d},
mbl:function mbl(d){this.a=d},
clo:function clo(d,e){this.c=d
this.a=e},
nGH(d){return new E.bPI(d,null)},
aKs(d,e,f,g,h){return new E.TV(d,h,e,g,f,null)}},I,E,M,D,O,At,Au,L,Av,Aw,P,Z,Ax,H,Ay,Az,AA,Q,AB,AC,AD,A5,A_,AE,AF,AG,AH,A6,AI,AJ,AK,R,AL,X,T,AM,AN,AO,A7,AP,A8,AQ,AR,A9,AS,AT,N,F,K,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,Aa,B3,B4,Y,B5,B6,Ab,B7,A0,Ac,A1,B8,B9,Ba,Bb,Bc,Bd,Be,Bf
J=c[1]
B=c[0]
C=c[2]
Ad=c[1052]
Ae=c[1053]
Af=c[1054]
Ag=c[1055]
A2=c[168]
A3=c[371]
G=c[361]
S=c[614]
Ah=c[1063]
Ai=c[1071]
U=c[1068]
Aj=c[1074]
Ak=c[1069]
Al=c[1073]
Am=c[1060]
An=c[408]
A4=c[792]
Ao=c[1066]
Ap=c[1077]
V=c[360]
Aq=c[1025]
W=c[419]
Ar=c[738]
As=c[354]
A=a.updateHolder(c[53],A)
I=c[1150]
E=c[84]
M=c[949]
D=c[245]
O=c[240]
At=c[185]
Au=c[306]
L=c[989]
Av=c[326]
Aw=c[382]
P=c[192]
Z=c[279]
Ax=c[221]
H=c[986]
Ay=c[562]
Az=c[352]
AA=c[456]
Q=c[220]
AB=c[992]
AC=c[284]
AD=c[991]
A5=c[178]
A_=c[210]
AE=c[1021]
AF=c[1018]
AG=c[355]
AH=c[1019]
A6=c[1020]
AI=c[749]
AJ=c[942]
AK=c[997]
R=c[347]
AL=c[171]
X=c[330]
T=c[372]
AM=c[641]
AN=c[1017]
AO=c[995]
A7=c[1048]
AP=c[1042]
A8=c[254]
AQ=c[894]
AR=c[624]
A9=c[308]
AS=c[1009]
AT=c[209]
N=c[364]
F=c[359]
K=c[381]
AU=c[275]
AV=c[236]
AW=c[1013]
AX=c[1014]
AY=c[228]
AZ=c[1086]
B_=c[201]
B0=c[1005]
B1=c[1006]
B2=c[320]
Aa=c[1030]
B3=c[1022]
B4=c[1035]
Y=c[553]
B5=c[637]
B6=c[1141]
Ab=c[864]
B7=c[1037]
A0=c[1038]
Ac=c[1041]
A1=c[1039]
B8=c[1040]
B9=c[218]
Ba=c[163]
Bb=c[1043]
Bc=c[1044]
Bd=c[1045]
Be=c[173]
Bf=c[1000]
A.d_w.prototype={
h(d){var x=this,w=null,v=E.cR(d)
return R.bA(w,!1,new A.hmW(x),x.d,w,!0,w,!1,w,w,!1,w,!0,C.r,!1,E.uN(B.a([null,(v==null?$.cP():v).dx],y.L)),w,w,new A.hmX(x,x.e),w,N.hE,!1,w,w,w,w,w,w)}}
A.bZQ.prototype={
p(){return new A.c_6()}}
A.c_6.prototype={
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
ciw(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.a7b(C.aC,Am.x9,v,M.DC,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cR(u)
if(x==null)x=$.cP()
u=w.a
return new O.qI(u.c.a.c,u.d,new A.iDU(x),new A.iDV(w),L.lt,v)},
cix(){return new AT.t6(new A.iEt(this),new A.iEu(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJo(this),null,this.a.c.a.c,null)}}
A.bXb.prototype={
h(d){var x=this,w=null,v=x.c.fN(x.e),u=x.d
return B.J(w,!0,w,E.w8(w,new A.iht(x,d),!1,w,w,B.d(u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,v),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,u,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,v)}}
A.aUW.prototype={
p(){return new A.c89(this.$ti.l("c89<1>"))}}
A.c89.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nGN(t,w.e,new A.jFh(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aTC.prototype={
p(){return new A.c_n()}}
A.c_n.prototype={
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
h(d){return new B.bv(new A.iMb(this),null,this.gc_(),null)}}
A.Hj.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,B7.La),null,null),24,null)}}
A.blY.prototype={
h(d){var x=null,w=E.cR(d),v=(w==null?$.cP():w).a,u=C.d.eh(H.bh,new A.jM8(this)),t=C.q.a5(u,3)
A:{if(0===t){w=v.at
break A}if(1===t){w=v.ay
break A}w=v.ch
break A}return B.b9(new E.iV(new E.iH(w,v.r,1.2,0,x,x,x,x,x,!1,Y.d2,1,x,x,x),x,1511+u,x,x),14,x)}}
A.c4l.prototype={
h(d){var x=null,w=E.cR(d),v=(w==null?$.cP():w).a
w=this.c?v.at:v.e
return B.b9(new E.iV(new E.iH(w,v.r,1.2,0,x,x,x,x,x,!1,Y.d2,1,x,x,x),x,419,x,x),this.d,x)}}
A.cgG.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.cR(d)
if(q==null)q=$.cP()
x=q.b
w=s.d
v=s.e
u=q.a.x
t=y.p
return E.bed(B.h(B.a([F.C(B.a([B.b6(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new F.au(1,C.R,B.d(w,r,r,r,r,r,r,r,r,r,x.f.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.c.d5(A3.a5),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),!1,r,s.f,w+", "+v,r)}}
A.VE.prototype={
xm(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.Q),v=J.O(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Z())
r.push(t.b.$1(t.a<x.length-1))}return E.beo(r,null,s)},
xl(){return this.xm(!0)},
h(d){var x=null
return B.h(B.a([E.a_D(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),this.xm(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.eoc.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cR(a8)
if(a7==null)a7=$.cP()
x=a7.a
w=$.dl()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.q.cs(C.d.aM(u,480,new A.lTZ())+479,480)*480
s=this.c
r=a7.b
q=x.x
p=B.d(s.aW(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r.y.u(q),a6,a6,a6,a6,a6)
o=y.p
n=B.a([],o)
for(u=G.a_(u,0,y.S),m=J.O(u.a),u=u.b,l=new G.a0(m,u),k=y.O,r=r.w,j=this.e,i=x.w,h=s.a===H.ao,g=w.a,f=w.b,w=w.c;l.B();){e=l.c
e=e>=0?new B.v(u+e,m.gF()):B.M(B.Z())
d=e.a
a0=e.b
e=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
e=s.gcr()[B.b5(e)-1]
a1=s.aW(a0)
a2=""+d
a3=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a4=(h?H.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1])[0]}else{a4=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a4=h?H.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1]}a5=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a2=B.h(B.a([new F.bn(1,C.a8,new A.dqT(a0/t,a3,new G.aw("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.u(a5.a===g&&a5.b===f&&a5.c===w?i:q),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new G.aw("today-day-label-"+a2,k))],o),C.h,a6,C.b,C.j,8,C.c)
n.push(new F.bn(1,C.a8,new B.dh(new B.fZ(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.bed(B.h(B.a([p,F.R(F.C(n,C.k,A0.AG,C.b,C.j,0,a6,a6),1)],o),C.k,a6,C.b,C.j,4,C.c),!1,L.iM,a6,a6,a6)}}
A.dqT.prototype={
h(d){var x=null,w=E.cR(d),v=(w==null?$.cP():w).a
w=this.d?v.at:v.ch
return B.Q(new B.u(14,x,new G.a5(new A.iwn(this,v,AL.rK(w,B.a([v.e],y.g),3)),x),x),x,x)}}
A.br3.prototype={
gfi(){var x=this.d
return x===$?this.d=At.zI(new A.lZI()):x},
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
return B.ae(E.bsy(null,new A.lZn(r),p,y.y),$async$cH)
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
bv(d){return this.bm3(d)},
bm3(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cGu(d)},
cGu(d){var x=0,w=B.ar(y.H),v=this,u,t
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
if(w){Ax.wp()
w=x.gfi()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.n2E(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fd(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
i5(){var x,w,v,u,t,s,r,q=this,p=q.a.c
if(!p.f||q.r||p.CW!=null)return
x=q.c
x.toString
p=new D.e(p.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.f)
for(v=0;v<4;++v){u=H.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new E.LT([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],new A.m_k(q,u),null,C.ap))}w.push(new E.LT(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.lrK(q),null,C.ap))
w.push(new E.LT(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.gip(),null,C.ap))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.et()
w.push(new E.LT(t,q.gi9(),Z.id(s,new B.cG(C.cT,!P.et(),!1,!1,r,C.aO),!0),C.ap))}E.o3x(x,w,p)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.TW(E.u1(B.b6(S.h3,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,r),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+Z.id(w,new B.cG(C.f8,!P.et(),!1,!1,v,C.aO),!0)
v=E.TW(E.u1(B.b6(AD.r6,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,v),v)
r=v}return r},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a7b(B.a([E.kb(B.d(R.T(v).ghP(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,B3.v7,!1,t,s.gdU(),!1)],y.p),t,x,M.a06,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.eWM)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bv(new A.lXZ(this),null,this.a.c,null)}}
A.edj.prototype={
h(d){var x,w=null,v=E.cR(d)
if(v==null)v=$.cP()
x=v.a
return B.J(w,w,w,F.C(B.a([B.b9(new E.iV(new E.iH(x.at,x.r,1.5,0,w,w,w,w,w,!1,Y.d2,1,w,w,w),B.Q(B.b6(B1.r7,w,w,x.ax,w,w,w,w,w,w,w,18,w,w),w,w),1402,w,w),36,w),new F.au(1,C.R,B.d("Stint",w,w,w,w,w,w,w,w,w,v.b.c,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aSS.prototype={
h(d){var x=null
return new B.a6(!0,new E.a_x(this.d,x,36,x,x),x)}}
A.d5Z.prototype={
h(d){var x=null
return R.bA(x,!1,new A.hCG(this),x,x,!0,x,!0,x,x,!1,x,!0,C.r,!1,x,x,x,this.f,x,N.ad,!1,x,this.e,x,x,x,x)}}
A.bhA.prototype={
h(d){var x,w,v,u,t,s,r=null,q=E.cR(d)
if(q==null)q=$.cP()
x=q.a
w=E.cR(d)
if(w==null)w=$.cP()
v=this.c
u=v?x.at:x.e
t=v?x.at:x.r
s=q.d.b
if(s==null)s=1.5
v=v?B.a9(r,r,!1,r,new A.ejS(x.ax,r),C.r,!1):r
return B.b9(new E.iV(new E.iH(u,t,s,0,r,r,r,r,r,!1,Y.d2,1,r,r,r),v,50412,r,r),w.x.e,r)}}
A.ejS.prototype={
J(d,e){var x=null,w=new E.lD(29801),v=e.a,u=e.b,t=new B.ab($.B().r,C.P,x,x,B.a([],y.v)),s=u*0.8
E.mF(t,w,new B.p(v*0.12,u*0.52),new B.p(v*0.4,s),0.6,0.6,!1,0,!0,!1,!1,x)
E.mF(t,w,new B.p(v*0.38,s),new B.p(v*0.9,u*0.18),0.8,0.8,!1,0,!0,!1,!1,x)
s=B.F()
s.r=this.b.gt()
s.b=C.a_
s.c=2
s.d=K.aQ
d.ab(t,s)},
X(d){return!d.b.i(0,this.b)}}
A.bWl.prototype={
h(d){var x=null,w=this.d
return new B.cU(B.J(x,x,w,E.w8(x,new A.i14(this),!1,x,x,B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.bhA(w,x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),x)}}
A.dw2.prototype={
h(d){var x,w=null,v=E.cR(d)
if(v==null)v=$.cP()
x=v.a.CW
return B.J(w,w,w,new B.n(Ay.ei,F.C(B.a([B.b6(S.it,w,w,x,w,w,w,w,w,w,w,16,w,w),F.R(B.d(this.c,w,w,w,w,w,w,w,w,w,v.b.w.u(x),w,w,w,w,w),1)],y.p),C.v,w,C.b,C.j,8,w,w),w),!1,w,w,w,w,w,!1,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,!0,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.bQP.prototype={
p(){return new A.edq(new B.al(null,y.t))}}
A.edq.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=O.uy(x,v.a.c,$.o9b())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.kO1(this),null,this.gfw().b,null)}}
A.clo.prototype={
p(){var x=null,w=y.z
return new A.br3(new F.cC(K.bv,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["Pn(A)","~(k0)","TQ(c)","A(ha)","~()","eH(c,D)","bX<~>()","a5()","a_A<~>(b(c))","DA(c)","b8(c,cC,~()?)","a5(c,b?)","ka<l>(c,D)","k9<a8?>(c,b?)","TV(c)","aKq(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","bew()","co(c,x)","bep(c,W<x>)","a_z(c,~(),A)","~(Y<en>)","beC(c,~(),A)","ben(c)","fg(c)","~(el)","ho(c,b?)","hu(c,D)","r(wJ)","aTC(c)","beA(c,~(~()))","~(eS)","l(ef)","~(ef)","VE(c,iF<aX>)","~(ew?)","a7d(b)","aKn(c,b?)","LV(dB)","~(ek)"])
A.hmX.prototype={
$0(){return this.b.$1(!this.a.d)},
$S:0}
A.hmW.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h=E.cR(d)
if(h==null)h=$.cP()
x=h.a
w=new Au.w(B.a([null,h.dx],y.L),e)
v=e.k(0,C.G)
u=w.gcQ()
t=u==null?i:u.a.$1(e)
if(t==null)if(v)t=i
else{if(e.k(0,C.B))u=x.r.C(0.14)
else u=e.k(0,C.T)?x.r.C(0.07):i
t=u}s=w.gO()
if(t==null)u=s==null?C.E:s
else u=s==null?t:B.dE(t,s)
r=h.c
r=E.tC(w,1/0,1/0,Math.max(44,52+r.b*r.c),0)
q=E.p2(w,d,I.clI)
p=y.p
o=B.a([],p)
n=e.k(0,C.t)
m=h.b.r.I(w.gH())
l=w.gP()
if(l==null)l=v?x.z:x.w
k=this.a
j=k.c
p=B.a([B.cc(j,i,i,C.az,!0,m.u(l),i,i,C.Q)],p)
o.push(F.R(B.h(E.nXS(p,i,n),C.v,i,C.b,C.f,0,C.c),1))
o.push(Aw.aW)
o.push(new B.a6(!0,new E.bQ0(e,k.d,E.hj(j.c),i,!1,i),i))
return E.FB(w,e,new B.aA(u,!0,new B.t(r,new B.n(q,F.C(o,C.h,i,C.b,C.j,0,i,i),i),i),i))},
$S:13}
A.iDU.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.f.u(w.a.x),C.a1,x,x,x,x)},
$S:59}
A.iDV.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
v=v.cW(x)
w=t[0]
return E.d_7(!0,null,x==="maya",e.c,v,t[3],u,w)},
$S:z+15}
A.iEt.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEu.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return F.C(B.a([F.R(E.a7c(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.u1(Aq.qc,f,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+10}
A.iJo.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iIK(x,v),null,v,null)},
$S:11}
A.iIK.prototype={
$2(b4,b5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=null,e="Task details",d="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a0="Estimate (minutes)",a1="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a2="Sch\xe4tzung (Minuten)",a3="Priority",a4="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a5="Priorit\xe4t",a6=this.a,a7=this.b,a8=a6.a.c.a.c.jG(a7.b.a),a9=a6.a.c.a.c,b0=a9.x===H.h7,b1=a7.b,b2=a7.c?a7.jl(new D.e(a9.b.b)):C.dE,b3=new A.iJ8()
a9=a6.a
x=a9.c
w=E.beb(C.aC,a6.giv(),B.d(new D.e(x.a.c.b.b).j(e,d,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),f,f,f,f,f,f,f,f,f,f,f,f,f,f,f))
if(b0){x=a6.cix()
v=x
x=a9
a9=v}else{a9=x.c
a9.toString
x=P.et()
x=Z.id(a9,new B.cG(C.cT,!P.et(),!1,!1,x,C.aO),!0)
a9=a7.ghS()?a6.a.c.gi9():f
u=a6.a
x=E.TW(E.AY(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),Ao.pk,!1,f,a9,!1),x)
a9=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(e,d,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.cN
q=y.p
s=B.a([E.nej(x.gV3(),t,B.a([new E.to(H.xY,new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),r),new E.to(H.h7,new D.e(u).pH(a8.length),r)],y.F),s,y.m)],q)
if(b0)s.push(a6.ciw())
else{x=E.nek(B.d(b1.a,f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),M.a07)
u=new D.e(a6.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a7c(f,!1,a6.gec(),!0,f,b2.v(0,"title"),f,f,f,f,f,f,f,u,f,1,f,!1,new A.iHj(a6,a7),f,f,f,f,f,f)
t=new D.e(a6.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a7c(f,!1,a6.giP(),!0,f,f,f,f,f,f,f,f,f,t,f,7,3,!1,new A.iHk(a6,a7),f,f,f,f,f,f)
r=$.dl()
p=new D.e(a6.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
o=B.U(2020,1,1,0,0,0,0)
n=B.U(2040,12,31,0,0,0,0)
n=E.nGB(r,b2.v(0,"due"),o,p,n,a7.gqF(),b1.f)
p=new D.e(a6.a.c.a.c.b.b).j(a0,a1,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a2)
o=b2.v(0,"estimate")
r=C.q.G(b1.r,5,480)
o=b3.$3$error(p,new B.a7(C.F,f,f,new B.u(220,f,E.nGJ(480,5,new A.iHl(a7,b1),new D.e(a6.a.c.a.c.b.b).j(a0,a1,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a2),5,r),f),f),o)
r=a6.a.c.a.c.b.b
p=new D.e(r).j(a3,a4,"\u512a\u5148\u5ea6",a5)
r=new D.e(r).j(a3,a4,"\u512a\u5148\u5ea6",a5)
m=y.W
l=B.cs([b1.w],m)
k=B.a([],y.D)
for(j=y.P,i=0;i<3;++i){h=L.j3[i]
g=new D.e(a6.a.c.a.c.b.b)
k.push(new E.to(h,[g.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),g.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),g.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][h.a],j))}r=b3.$2(p,E.neh(!0,new A.iHm(a7,b1),k,l,r,m))
p=b3.$2(new D.e(a6.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),new G.a5(new A.iHn(a6,b1,a7),f))
m=a6.a.c.a.c.b.b
l=b1.z
m=B.a([new A.bWl(new D.e(m).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),b1.y,new A.iHo(a7,b1),f),new A.d_w(B.d(new D.e(m).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),f,f,f,f,f,f,f,f,f,f,f,f,f,f,f),l,new A.iHq(a7,b1),f)],q)
if(l){l=a6.a.c.a.c.b.b
m.push(new A.bXb(new D.e(l),new D.e(l).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),b1.Q,new A.iHr(a7),f))}C.d.D(s,B.a([new B.a7(C.F,f,f,x,f),u,t,new G.a5(new A.iHs(a6,b2,b1,a7),f),n,o,r,p,E.beo(m,f,f)],q))}return F.pL(!1,A.aKs(B.h(s,C.k,f,C.b,C.j,24,C.c),a9,720,!0,w),new A.iHt(a6),y.X)},
$S:z+13}
A.iJ8.prototype={
$3$error(d,e,f){var x=null
return E.Jb(e,!0,x,f,x,x,x,x,d,x,!1)},
$2(d,e){return this.$3$error(d,e,null)},
$S:345}
A.iHt.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iHj.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHk.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHs.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gR()
w=(x==null?C.w:x).Z(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=u.v(0,"project")
s=m.c
r=y.s
q=B.a([],r)
for(p=0;p<3;++p)q.push(H.bh[p].a)
o=m.d
n=y.N
q=E.ne8(x.a.c.a.c.gkX(),t,l,v,new A.iEL(o,s),q,s.d,n)
v=new D.e(x.a.c.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=u.v(0,"assignee")
t=new D.e(x.a.c.a.c.b.b).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
r=B.a([],r)
for(p=0;p<5;++p)r.push(H.bT[p].a)
return F.bc(K.K,B.a([new B.u(k,l,q,l),new B.u(k,l,E.ne8(x.a.c.a.c.gkU(),u,t,v,new A.iEW(o,s),r,s.e,n),l)],y.p),K.av,C.y,K.K,24,16,l)},
$S:z+5}
A.iEL.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iEW.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.iHl.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oy(C.i.a2(d))
x.W()}},
$S:92}
A.iHm.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d.gcL(d))
x.W()
return null},
$S:z+20}
A.iHn.prototype={
$2(d,e){var x,w,v,u,t,s=this,r=null,q="Planning",p="Fieldwork",o="\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a",n="\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af",m="Feldarbeit",l=s.a,k=y.p
if(new B.b2(H.hP,new A.iEZ(l,d),y.G).aM(0,0,new A.iF_())+16+6+24+8<=e.b){k=B.a([],k)
for(x=s.b.x.a,w=s.c,v=0;v<3;++v){u=H.hP[v]
t=new D.e(l.a.c.a.c.b.b)
k.push(new E.bPB(new B.N([t.j(q,"\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),t.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),t.j(p,o,n,m)][u.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),x.k(0,u),new A.iF0(w,u),r))}l=new B.a7(C.F,r,r,A9.i3(k,K.av,8,8),r)}else{k=B.a([],k)
for(x=s.b.x.a,w=s.c,v=0;v<3;++v){u=H.hP[v]
t=new D.e(l.a.c.a.c.b.b)
k.push(new A.bWl([t.j(q,"\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),t.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),t.j(p,o,n,m)][u.a],x.k(0,u),new A.iF1(w,u),r))}l=E.beo(k,r,r)}return l},
$S:9}
A.iEZ.prototype={
$1(d){var x=this.b,w=new D.e(this.a.a.c.a.c.b.b).bhf(d),v=E.cR(x)
return A2.Ak(x,w,(v==null?$.cP():v).b.e)},
$S:z+27}
A.iF_.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.iF0.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iF1.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iHo.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d)
x.W()
return null},
$S:3}
A.iHq.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iHr.prototype={
$1(d){var x=this.a
x.b=x.b.oD(d)
x.W()
return null},
$S:2}
A.iht.prototype={
$0(){return this.bl7()},
bl7(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:q={}
p=v.a
o=p.e
q.a=new R.ew(C.q.cs(o,60),C.q.a5(o,60),0)
o=new A.ihz(q,p)
u=v.b
t=y.J
x=B.a2(u,C.ab,y.w).w.a.a<600?2:4
break
case 2:s=B.d(p.d,null,null,null,null,null,null,null,null,null,null,null,null,null,null,null)
x=5
return B.ae(E.nms(o,u,B.a([new B.aI(new A.ih3(q,p),null)],y.p),s,t),$async$$0)
case 5:r=e
x=3
break
case 4:x=6
return B.ae(E.bsy(null,new A.ih4(q,p,o),u,t),$async$$0)
case 6:r=e
case 3:if(r!=null&&u.e!=null)p.r.$1(r.a*60+r.b)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.ihz.prototype={
$1(d){return new A8.fg(new A.ihm(this.a,this.b),null)},
$S:7}
A.ihm.prototype={
$2(d,e){var x=this.a
return E.nGZ(this.b.d,new A.ihi(x,e),x.a)},
$S:z+29}
A.ihi.prototype={
$1(d){if(d!=null)this.b.$1(new A.ihe(this.a,d))},
$S:z+34}
A.ihe.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ih3.prototype={
$1(d){var x=null
return E.AY(!1,B.d(this.b.c.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.igQ(this.a,d),!1)},
$S:z+9}
A.igQ.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.ih4.prototype={
$1(d){var x=null,w=this.b,v=B.d(w.d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=this.c.$1(d)
w=w.c
return E.bek(B.a([E.TO(B.d(w.j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.igO(d),!1,x),E.AY(!1,B.d(w.j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.igP(this.a,d),!1)],y.p),u,v)},
$S:z+2}
A.igO.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.igP.prototype={
$0(){var x=this.a.a
B.aB(this.b,!1).aQ(x)
return null},
$S:0}
A.keZ.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d))},
$S:4}
A.lkN.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.lkC.prototype={
$1(d){return A.nj9(new A.lkm(this.a))},
$S:103}
A.lkm.prototype={
$1(d){var x=this.a
return new B.bv(new A.lk7(x),null,x.a.c,null)},
$S:136}
A.lk7.prototype={
$2(d,e){return new G.a5(new A.ljL(this.a),null)},
$S:z+11}
A.ljL.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.ljg(w,x),new A.ljr(),new A.ljC(w),new A.ljH(w,x),462,new A.ljI(w),v,null,y.N)},
$S:z+12}
A.ljI.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.ljH.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oyD(x),this.b)},
$S:7}
A.ljr.prototype={
$1(d){return E.neb(d,null,y.H)},
$S:z+8}
A.ljg.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.liw(e,x),null),this.b)},
$S:88}
A.liw.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bZQ(this.b,x,new G.aw(x,y.O))}return x},
$S:9}
A.ljC.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.beb(C.aC,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.ep&&t.gjo().length!==0
x=B.b6(B0.v2,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.aKs(A.oEI(AU.oY(E.a7b(C.aC,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),M.DC,w),!1,!1,!1,t)),v,v,!1,s)},
$S:z+14}
A.ldS.prototype={
$0(){return A.nOB(this.a)},
$S:0}
A.lfl.prototype={
$1(d){return d.lm()},
$S:z+1}
A.lgL.prototype={
$2(d,e){var x=null
return E.nGx(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lgQ(e),!0)},
$S:300}
A.lgQ.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lh_.prototype={
$1(d){var x=this.a.a.c
new A.lfI(d).$1(x.c)
x.W()
return null},
$S:1}
A.lfI.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.lh0.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.lh1.prototype={
$0(){var x=this.a.a.c
new A.lfH().$1(x.c)
x.W()
return null},
$S:0}
A.lfH.prototype={
$1(d){return d.a=L.fl},
$S:z+1}
A.lh2.prototype={
$0(){var x=this.a.a.c
new A.lgK(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lgK.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+1}
A.lh3.prototype={
$0(){var x=this.a.a.c
new A.lgJ(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lgJ.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+1}
A.lh4.prototype={
$0(){return this.a},
$S:z+16}
A.lh5.prototype={
$2(d,e){var x=this.a,w=x[e]
return new G.co(A.oxs(this.b,w,e<x.length-1),new G.aw("task-frame-row-"+w.a,y.O))},
$S:z+17}
A.l7L.prototype={
$2(d,e){var x,w,v=this.a,u=new D.e(v.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),t=B.a([],y.h)
for(x=J.O(e),w=this.b;x.B();)t.push(w[x.gF()])
return E.nea(new A.l7H(v),t,u)},
$S:z+18}
A.l7H.prototype={
$3(d,e,f){return E.u1(A4.nS,e,null,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"))},
$S:z+19}
A.l8t.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l8B.prototype={
$0(){var x=this.a,w=this.b
return A.bpv(x,w,new A.l7W(x,w,this.c))},
$S:0}
A.l7W.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.l8C.prototype={
$0(){return A.nOp(this.a,this.b)},
$S:0}
A.l71.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+3}
A.l72.prototype={
$1(d){return d.y},
$S:z+3}
A.l73.prototype={
$0(){var x=this.a,w=this.b
return A.bpv(x,w,new A.l6U(x,w,this.c))},
$S:0}
A.l6U.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l7e.prototype={
$0(){return A.eiC(this.a,this.b)},
$S:0}
A.l7p.prototype={
$0(){return A.nOp(this.a,this.b)},
$S:0}
A.l8Y.prototype={
$3(d,e,f){var x=this.a
return E.TW(E.u1(A4.nS,e,null,x),x)},
$S:z+21}
A.lf6.prototype={
$0(){var x=this.a,w=x.a.c.oG(this.b),v=x.gfi(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.n2E(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.leV(x,w))},
$S:0}
A.leV.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.lez.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bh[w]
t.push(new E.Pn(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Hj(new A.blY(v.a,u),u),u,u,new A.lem(d,v),!1,u,u))}return E.beo(t,u,u)},
$S:z+22}
A.lem.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.leK.prototype={
$0(){return this.a.a.c.ov(this.b,this.c)},
$S:0}
A.ldz.prototype={
$0(){return A.l9s(this.a)},
$S:10}
A.lca.prototype={
$1(d){return new A8.fg(new A.lbE(this.a,this.b),null)},
$S:z+23}
A.lbE.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lbn(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:121}
A.lbn.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.q)
for(q=y.x,p=0;p<3;++p){o=L.iV[p]
n=new D.e(x.a.c.b.b)
r.push(new E.zX(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.hmx(r,u,new A.laO(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Z)
for(m=y.dd,p=0;p<3;++p){o=L.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.zX(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.hmx(n,u,new A.laP(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=E.ne7(j,j,l.gkX(),r,new A.laQ(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bT[p].a)
return F.bc(K.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.ne7(j,j,x.a.c.gkU(),l,new A.laR(t,q),n,j,t.d,k),j)],y.p),K.av,C.y,K.K,16,24,j)},
$S:z+5}
A.laO.prototype={
$1(d){return this.b.$1(new A.l9P(this.a,d))},
$S:z+24}
A.l9P.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.laP.prototype={
$1(d){return this.b.$1(new A.l9E(this.a,d))},
$S:z+38}
A.l9E.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.laQ.prototype={
$1(d){return this.b.$1(new A.l9D(this.a,d))},
$S:17}
A.l9D.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.laR.prototype={
$1(d){return this.b.$1(new A.l9C(this.a,d))},
$S:17}
A.l9C.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lc_.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.TO(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lbP(w,d),!1,x),E.AY(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lbS(this.a,w,d),!1)],y.p)},
$S:187}
A.lbP.prototype={
$0(){A.nOB(this.a)
this.b.$0()},
$S:0}
A.lbS.prototype={
$0(){var x=this.b.a.c
new A.lbo(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbo.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.m2J.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+26}
A.maJ.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maU.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.ma6(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qd(r,v.gaf(r)-1))
w.push(E.TO(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,t,new A.mah(d),!1,t))
if(v.gf6(r))w.push(v.gb5(r))
return E.bek(w,x,s)},
$S:z+2}
A.ma6.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mah.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lwD.prototype={
$0(){return new G.a5(new A.lwn(this.a,this.b,this.c),null)},
$S:z+7}
A.lwn.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.C(B.a([F.R(i,1),new B.u(280,n,A.nP4(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nP4(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.cR(m)
x=(m==null?$.cP():m).b
m=h.c
m.toString
m=E.cR(m)
if(m==null)m=$.cP()
i=h.a.c
w=i.jb(i.Q)
i=h.a.c
v=i.b.e
u=AY.vc(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn4()
q=E.nGE(n,s,n,u.b,n,new D.e(i).ps(w,v),160*C.i.G(t,1,1.6),u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.f.u(m.a.x),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aW(v),n,n,n,n,n,n,n,n,n,x.c,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oU(w,v),n,n,n,n,n,n,n,n,n,x.w,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.C(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oA2(h,h.a.c.Q))
i=A.lrK(h)
m.push(E.AY(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),W.ek,!1,n,i,!1))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oze(h,l)
m=l?F.C(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.ovA(h)
if(m==null){m=B.a([new A_.hI(A.nN3(h),150,8,n),A.nMK(h)],k)
if(o!=null)m.push(o)
m.push(A.nMy(h,220))}else{i=B.aL(A.nN3(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A_.hI(i,150,8,n),new A_.hI(B.a([A.nMK(h),A.nMy(h,Math.max(220,m*7/12-46))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lqn.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lqo.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cR(p)
x=(p==null?$.cP():p).b.e
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=B_.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oY(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:97}
A.lqp.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lpT.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:116}
A.lpI.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.lrS.prototype={
$0(){return A.lqV(this.a)},
$S:10}
A.lrw.prototype={
$1(d){return new A.aTC(this.a.a.c,this.b)},
$S:z+28}
A.lrl.prototype={
$1(d){var x=null
return B.a([E.AY(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),W.ek,!1,x,new A.lr8(this.a,d),!1)],y.p)},
$S:199}
A.lr8.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.ls5.prototype={
$0(){return A.lvF(this.a)},
$S:10}
A.lwb.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bek(B.a([E.TO(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lvR(d),!1,x),E.AY(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lw1(d),!1)],y.p),x,v)},
$S:z+2}
A.lvR.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lw1.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lpy.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t)
return B.J(w,!0,w,E.w8(w,new A.lpl(t,x.d,v,x.e,u,x.f,x.r),!1,w,w,B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,u.$1(t)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:222}
A.lpl.prototype={
$0(){return this.blh()},
blh(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.m9Z(new A.lp3(p,u,r),new A.lpb(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lpb.prototype={
$1(d){var x=this,w=x.f
return new A.aUW(x.b,x.c,x.d,x.e,new A.loU(x.a,w),null,w.l("aUW<0>"))},
$S(){return this.f.l("aUW<0>(c)")}}
A.loU.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lp3.prototype={
$1(d){var x=null
return B.a([E.AY(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.loV(this.a,d),!1)],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.loV.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.luY.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.cW("maya"),t=B.d(v.a.c.cW("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.w8(new A.aSS(u,x),x,!1,x,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.lv8.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=this.b,p=B.b6(AZ.ra,x,x,q,x,x,x,x,x,x,x,x,x,x)
q=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,B.dj(x,x,q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x),x,x,x,x,x)
return B.J(x,!0,x,E.w8(new A.Hj(p,x),A.ozq(t),!1,x,x,q,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:222}
A.lvj.prototype={
$1(d){var x=this.a
new A.ltj(x,d).$0()
x.W()
return null},
$S:z+30}
A.ltj.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ltp.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.ltA.prototype={
$1(d){var x=this.a
new A.ltb(x,d).$0()
x.W()
return null},
$S:8}
A.ltb.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.ltL.prototype={
$1(d){return d.c},
$S:z+31}
A.ltW.prototype={
$1(d){var x=this.a
new A.lt0(x,d).$0()
x.W()
return null},
$S:z+32}
A.lt0.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lu_.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:295}
A.lu0.prototype={
$1(d){var x=this.a
new A.lsQ(x,d).$0()
x.W()
return null},
$S:3}
A.lsQ.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lu1.prototype={
$1(d){var x=this.a
new A.lsF(x,d).$0()
x.W()
return null},
$S:8}
A.lsF.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.lvz.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,F.C(B.a([A.nGH(B.d(w?"Cmd":"Ctrl",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),A.nGH(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))],y.p),C.h,x,C.b,C.f,4,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:172}
A.lu2.prototype={
$1(d){var x=null
return E.w8(x,x,!1,x,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"),x)},
$S:z+0}
A.lu3.prototype={
$1(d){var x=null
return E.w8(x,x,!1,x,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"),x)},
$S:z+0}
A.lu4.prototype={
$1(d){var x=null
return E.w8(I.fnm,x,!1,x,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,8,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.lu6.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.C(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:49}
A.jFh.prototype={
$1(d){var x=this.a
x.n(new A.jF8(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jF8.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iMb.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qK(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0),k=y.p
k=B.a([E.nGC($.dl(),p.v(0,"start"),m,o,l,q.gpB(),n),E.beo(B.a([new A.bXb(r,r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iLR(t),u)],k),u,u)],k)
x=p.v(0,"end")
if(x!=null)k.push(new A.dw2(x,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
n=B.a([],y.o)
for(m=y.bv,w=0;w<3;++w){v=H.bh[w]
n.push(new E.zX(v.a,D.aW(v.b,s),m))}k.push(E.hmx(n,o,new A.iM1(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
k.push(E.a7c(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iM4(t),u,u,u,u,u,u))
return B.h(k,C.k,u,C.b,C.f,16,C.c)},
$S:87}
A.iLR.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLy(x,d).$0()
w.W()
return null},
$S:2}
A.iLy.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iM1.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLv(x,d).$0()
w.W()
return null},
$S:1}
A.iLv.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iM4.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLk(x,d).$0()
w.W()
return null},
$S:1}
A.iLk.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lMA.prototype={
$0(){return new G.a5(new A.lLN(this.a),null)},
$S:z+7}
A.lLN.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gR()
x=(a3==null?C.w:a3).Z(1)
w=a5.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===H.ao?"\u060c ":" \xb7 "
a3=this.a
t=a3.a.c.gnN()
s=new D.e(a3.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
A.eky(a3,1)
r=y.Y
q=B.a([],r)
if(t.length===0)q.push(new A.lKJ(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lKU(a3,t[o]))
q.push(new A.lL4(a3,t))
n=new A.VE(s,q,AO.ik)
m=a3.a.c.gnZ()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
A.eky(a3,v?3:2)
q=B.a([],r)
if(m.length===0)q.push(new A.lLf(a3))
for(p=G.a_(m,0,y._),l=J.O(p.a),p=p.b,k=new G.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.Z())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lLq(j,a3))}q.push(new A.lLB(a3))
h=new A.VE(s,q,A1.nx)
g=a3.a.c.gmJ()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
A.eky(a3,v?4:5)
q=B.a([],r)
if(g.length===0)q.push(new A.lKd(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lKe(g[o],a3))
f=new A.VE(s,q,A1.nz)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
A.eky(a3,v?2:3)
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lKf(H.bT[o],a3))
e=new A.VE(s,r,A1.m8)
s=a3.a.c.jw(H.iQ)
d=O.lm(new A.lKg(a3,v,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.lMe()
a0=new G.co(A.oBQ(a3),a3.w)
a1=new G.co(A.oCd(a3),a3.y)
r=a3.a.c.b.b
q=$.dl()
p=new D.e(r).gcr()[B.b5(q)-1]
l=r===H.ao?"\u060c ":" \xb7 "
q=new D.e(r).hH(q)
r=a3.c
r.toString
r=E.cR(r)
if(r==null)r=$.cP()
k=a3.c
k.toString
k=E.cR(k)
if(k==null)k=$.cP()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.f.u(k.a.x),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.cR(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.cP():q).b.a,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([X.lT(a2,B.a([new X.fu(a2,a2,B.a([a0,C.an,a1],p))],y.T),A0.nX,T.dC,T.fD),A.oBa(a3,n,e,t.length!==0),F.C(B.a([F.R(s.$1(B.a([h,f],p)),1),F.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.iy(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:9}
A.lKJ.prototype={
$1(d){var x=null
return E.w8(x,x,!1,x,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lKU.prototype={
$1(d){return A.oBp(this.a,this.b,d)},
$S:58}
A.lL4.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).nY(new B.aU(t,new A.lK3(),B.aM(t).l("aU<1>")).gaf(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.w8(I.fnt,new A.lK4(w),!1,x,v,u,x,x)},
$S:z+0}
A.lK3.prototype={
$1(d){return d.y},
$S:z+3}
A.lK4.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lLf.prototype={
$1(d){var x=null
return E.w8(x,x,!1,x,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lLq.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.w8(new A.Hj(new A.blY(w,t),new G.aw("today-blocks-lead-"+r,y.O)),t,!1,t,B.d(new D.e(v).nM(q)+A.ngL(s)+s.a.c.c4(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,t)},
$S:58}
A.lLB.prototype={
$1(d){var x=null,w=this.a
return E.w8(I.fnE,new A.lJU(w),!1,x,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.lJU.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lKd.prototype={
$1(d){var x=null
return E.w8(x,x,!1,x,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lKe.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.w8(new A.Hj(Af.C8,new G.aw("today-later-lead-"+w.a,y.O)),new A.lJJ(v,w),!1,x,B.d(new D.e(u).gcr()[B.b5(w.f)-1]+A.ngL(v)+v.a.c.c4(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.lJJ.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lKf.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.w8(new A.aSS(x,new G.aw("today-team-lead-"+t,y.O)),v,!1,v,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v,v)},
$S:z+0}
A.lKg.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this.a,p=new D.e(q.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten")
A.eky(q,this.b?5:4)
x=B.a([],y.Y)
if(J.fh(q.a.c.z.a[0]))x.push(new A.lJH(q))
for(w=G.a_(q.a.c.z.a[0],0,y.n),v=J.O(w.a),w=w.b,u=new G.a0(v,w),t=this.c;u.B();){s={}
r=u.c
r=r>=0?new B.v(w+r,v.gF()):B.M(B.Z())
s.a=s.b=null
s.b=r.a
s.a=r.b
x.push(new A.lJI(s,q,t,e))}return new A.VE(p,x,B8.pL)},
$S:z+33}
A.lJH.prototype={
$1(d){var x=null
return E.w8(x,x,!1,x,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lJI.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=S.cW
break
case 1:x=AI.lG
break
case 2:x=Ag.zc
break
case 3:x=Aa.kC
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
return E.w8(new A.Hj(x,new G.aw("today-feed-lead-"+r,y.O)),t,!1,t,B.d(v+u.c+B.jF(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t,t)},
$S:z+0}
A.lMe.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lDZ.prototype={
$3$level(d,e,f){var x=f?T.fD:T.m5
return X.lT(null,B.a([new X.fu(null,null,B.a([d,C.an,e],y.p))],y.T),A0.nX,T.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:174}
A.lGg.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+3}
A.lGl.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.bsy(null,new A.lGX(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lGX.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a,m=B.d(n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),l=p.b,k=B.a([E.TO(B.d(new D.e(l.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,new A.lGy(d),!1,o)],y.p),j=p.c,i=C.i.G(j,1,1.6)
j=j>1.4?4:6
x=new D.e(l.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.f)
for(v=p.d,u=v.length,t=y.s,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=l.a.c
w.push(new E.LT(D.aW(r.b,q.b.b),new A.lGz(d,r),o,B.a([q.c4(r.d)],t)))}return E.bek(k,B.J(o,o,o,new B.t(new B.D(0,1/0,0,52*i*j),E.nGz(!0,w,o,x,o),o),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o),m)},
$S:z+2}
A.lGy.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lGz.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lFo.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).oa(s)
u=new D.e(u.a.c.b.b).oJ(x)
t=w.e
t=w.d?t.w:t.x
return new B.hf(B.J(v,v,v,Az.cJ(C.F,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.y.v6(t,A3.a5,44,1.1),v,C.U,v,v,v),AA.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lGh.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lGi.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.AY(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Ai.G1,!1,A6.hG,s.gop(),!1)
s=u.b.length===0
x=s?t:u.c
w=E.kb(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,U.FY,!1,A6.i_,x,!1)
if(u.d)v=A5.tq(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.AY(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),U.FX,!1,t,s,!1)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new F.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lIR.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj6().length)
t=new D.e(o.a.c.b.b).aW(this.b)
v=o.a.c.b.b
s=new A.cgG(A7.lF,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lIv(o),Ac.w3)
r=new A.cgG(Aa.kC,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lIw(o),Ac.w4)
q=new A.eoc(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new Av.e8(F.C(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lIv.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lIw.prototype={
$0(){return this.a.bv(H.f9)},
$S:0}
A.lEg.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.jM8.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.lTZ.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iwn.prototype={
$2(d,e){var x,w=null,v=this.b,u=AC.e3(v.f,-1,C.O,1),t=this.a.c
if(t<=0)t=Ab.oe
else{x=e.d
x=new B.u(14,C.i.G(x*t,14,x),new B.aA(this.c,!0,w,w),w)
t=x}return new B.ad(new B.ah(v.e,w,u,w,w,w,w,C.V),C.S,new B.a7(An.be,w,w,t,w),w)},
$S:250}
A.lZI.prototype={
$1(d){return new E.a7d(d,null)},
$S:z+35}
A.lZn.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bek(B.a([E.TO(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lZd(d),!1,x),E.kb(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,!0,x,new A.lZh(d),!1),E.AY(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lZi(d),!1)],y.p),u,v)},
$S:z+2}
A.lZd.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZh.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZi.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_k.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lXZ.prototype={
$2(a0,a1){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i="Add entry",h="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",g="Eintrag hinzuf\xfcgen",f="Fieldwork Studio",e=this.a,d=e.a.c
if(!d.f){d=d.b.b
x=B.d(new D.e(d).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
return A.aKs(E.a7b(B.a([E.AY(!1,B.d(new D.e(d).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,!1,j,new A.lXS(e),!1)],y.p),j,j,M.b1x,x),j,j,!0,j)}d=d.b.b
x=new D.e(d).j(i,h,"\u8a18\u9332\u3092\u8ffd\u52a0",g)
d=new D.e(d).j(i,h,"\u8a18\u9332\u3092\u8ffd\u52a0",g)
w=E.TW(E.u1(W.ek,A.lrK(e),j,d),x)
x=B.a([],y.a)
for(d=G.a_(B.a([new B.v(e.w,N.aG),new B.v(e.x,N.bp),new B.v(e.y,N.bp),new B.v(e.z,N.aG)],y.U),0,y.b),v=J.O(d.a),d=d.b,u=new G.a0(v,d);u.B();){t=u.c
t=t>=0?new B.v(d+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=e.a.c.b.b
x.push(new E.a7e(r.a,new D.e(t).gkh()[s].a,new B.N(new D.e(t).gkh()[s].b,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),r.b))}d=e.a.c
v=d.CW
u=B.a([],y.E)
for(q=0;q<4;++q){t=H.bJ[q].a
p=Ah.rq[t]
o=new D.e(e.a.c.b.b)
u.push(new E.Ja(new B.c4(p,j,j,j,j,j,j,j,j,j,j,j,j,j),[o.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),o.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),o.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t]))}t=e.a.c
p=t.r
o=t.as
t=t.cW("maya")
n=e.a.c
m=n.b.b
l=new D.e(m).j(f,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",f)
m=new D.e(m).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
n=n.cW("maya")
switch(e.a.c.r.a){case 0:k=A.oCL(e)
break
case 1:k=A.oyQ(e)
break
case 2:k=A.ozP(e)
break
case 3:k=A.ozB(e)
break
default:k=j}return E.nH0(new E.bet(u,p.a,new A.lXU(e),k,j,!1,I.fq3,w,new G.a5(new A.lXV(e,w),j),new A.d5Z(t,l,m+", "+n,new A.lWQ(e),j),o==null,j),d.gpE(),v,x)},
$S:138}
A.lXS.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(H.bj)
return null},
$S:0}
A.lXU.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lXV.prototype={
$2(d,e){var x=null,w="Add entry",v="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",u="Eintrag hinzuf\xfcgen",t=this.a,s=new D.e(t.a.c.b.b).j(w,v,"\u8a18\u9332\u3092\u8ffd\u52a0",u),r=E.cR(d),q=A2.Ak(d,s,(r==null?$.cP():r).b.e)
s=e.b
if(q+36>s)return new B.a7(C.F,x,x,this.b,x)
s=q+18+8+36<=s?W.ek:x
r=A.lrK(t)
return E.AY(!1,B.d(new D.e(t.a.c.b.b).j(w,v,"\u8a18\u9332\u3092\u8ffd\u52a0",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),s,!1,x,r,!1)},
$S:9}
A.lWQ.prototype={
$0(){return this.a.bv(H.o4)},
$S:0}
A.hCG.prototype={
$3(d,e,f){var x,w,v,u,t,s,r,q,p,o=null,n=E.cR(d)
if(n==null)n=$.cP()
x=n.a
if(e.k(0,C.B))w=x.r.C(0.14)
else w=e.k(0,C.T)?x.r.C(0.07):C.E
v=this.a
u=v.c
t=n.b
s=B.d(u,o,o,o,o,o,o,o,o,o,t.r.u(x.w),o,o,o,o,o)
r=e.k(0,C.t)
q=E.hj(u)
p=y.p
return new B.aA(w,!0,new B.t(B6.J5,new B.n(AJ.uT,F.C(B.a([new A.aSS(u,o),Ab.oe,F.R(B.h(B.a([s,new B.n(AM.mN,E.pQ(3.6,B.d(v.d,o,o,o,o,o,o,o,o,o,t.w,o,o,o,o,o),o,1,q,r,o),o)],p),C.v,o,C.b,C.f,0,C.c),1)],p),C.h,o,C.b,C.j,0,o,o),o),o),o)},
$S:311}
A.i14.prototype={
$0(){var x=this.a
return x.e.$1(!x.d)},
$S:0}
A.kO1.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kO2(w),t=new A.kO3(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nGv(q,new A.kNZ(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kO_(u),new A.kO0(u),L.i8,s,"Stint")},
$S:z+36}
A.kO2.prototype={
$1(d){var x=this.a
return new A.clo(x.gfw(),x.e)},
$S:7}
A.kO3.prototype={
$1(d){var x=this.a,w=E.o3M(x.r,x.f,d)
if(x.c)return w.lD(Bf.hY)
return w},
$S:z+37}
A.kO_.prototype={
$1(d){return B.a([A.nj9(this.a)],y.j)},
$S:150}
A.kO0.prototype={
$1(d){return A.nj9(this.a)},
$S:103}
A.kNZ.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oE(!0,q)
r=this.a
x=B.az(y.C,y.aI)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kNX(r))}e.toString
return new O.ho(s,B.hy(Be.Dn(new AG.hw(x,e,t),new A.kNY(r)),q),t)},
$S:z+25}
A.kNY.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kNX.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mbl.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:128};(function installTearOffs(){var x=a._instance_0u
x(A.c_6.prototype,"giv","cd",6)
var w
x(w=A.br3.prototype,"gi9","hl",4)
x(w,"gip","eb",6)
x(w,"gkT","i5",4)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(B.i,[A.d_w,A.bXb,A.Hj,A.blY,A.c4l,A.cgG,A.VE,A.eoc,A.dqT,A.edj,A.aSS,A.d5Z,A.bhA,A.bWl,A.dw2])
x(B.dR,[A.hmX,A.iht,A.ihe,A.igQ,A.igO,A.igP,A.ldS,A.lh0,A.lh1,A.lh2,A.lh3,A.lh4,A.l8t,A.l8B,A.l7W,A.l8C,A.l73,A.l6U,A.l7e,A.l7p,A.lf6,A.leV,A.lem,A.leK,A.ldz,A.l9P,A.l9E,A.l9D,A.l9C,A.lbP,A.lbS,A.mah,A.lwD,A.lqn,A.lqp,A.lrS,A.lr8,A.ls5,A.lvR,A.lw1,A.lpl,A.loV,A.ltj,A.ltb,A.lt0,A.lsQ,A.lsF,A.jF8,A.iLy,A.iLv,A.iLk,A.lMA,A.lK4,A.lJU,A.lJJ,A.lGl,A.lGy,A.lGz,A.lIv,A.lIw,A.lEg,A.lZd,A.lZh,A.lZi,A.m_k,A.lXS,A.lWQ,A.i14,A.kNY,A.kNX])
x(B.d6,[A.hmW,A.iEt,A.iEu,A.iJ8,A.iHj,A.iHk,A.iEL,A.iEW,A.iHl,A.iHm,A.iEZ,A.iF0,A.iF1,A.iHo,A.iHq,A.iHr,A.ihz,A.ihi,A.ih3,A.ih4,A.keZ,A.lkN,A.lkC,A.lkm,A.ljI,A.ljH,A.ljr,A.ljC,A.lfl,A.lgQ,A.lh_,A.lfI,A.lfH,A.lgK,A.lgJ,A.l7H,A.l71,A.l72,A.l8Y,A.lez,A.lca,A.laO,A.laP,A.laQ,A.laR,A.lc_,A.lbo,A.maJ,A.maU,A.ma6,A.lpT,A.lpI,A.lrw,A.lrl,A.lwb,A.lpy,A.lpb,A.loU,A.lp3,A.luY,A.lv8,A.lvj,A.ltp,A.ltA,A.ltL,A.ltW,A.lu_,A.lu0,A.lu1,A.lvz,A.lu2,A.lu3,A.lu4,A.jFh,A.iLR,A.iM1,A.iM4,A.lKJ,A.lKU,A.lL4,A.lK3,A.lLf,A.lLq,A.lLB,A.lKd,A.lKe,A.lKf,A.lJH,A.lJI,A.lMe,A.lDZ,A.lGg,A.lGX,A.lFo,A.jM8,A.lZI,A.lZn,A.lXU,A.hCG,A.kO2,A.kO3,A.kO_,A.kO0,A.mbl])
x(B.k,[A.bZQ,A.aUW,A.aTC,A.bQP,A.clo])
x(B.m,[A.c_6,A.c89,A.c_n,A.br3,A.edq])
x(B.dV,[A.iDU,A.iDV,A.iJo,A.iIK,A.iHt,A.iHs,A.iHn,A.iF_,A.ihm,A.lk7,A.ljL,A.ljg,A.liw,A.lgL,A.lh5,A.l7L,A.lbE,A.lbn,A.m2J,A.lwn,A.lqo,A.lu6,A.iMb,A.lLN,A.lKg,A.lGh,A.lGi,A.lIR,A.lTZ,A.iwn,A.lXZ,A.lXV,A.kO1,A.kNZ])
w(A.ejS,B.hK)})()
B.cy(b.typeUniverse,JSON.parse('{"d_w":{"i":[],"b":[]},"bZQ":{"k":[],"b":[]},"aUW":{"k":[],"b":[]},"aTC":{"k":[],"b":[]},"c_n":{"m":["aTC"]},"VE":{"i":[],"b":[]},"br3":{"m":["clo"]},"bQP":{"k":[],"b":[]},"clo":{"k":[],"b":[]},"c_6":{"m":["bZQ"]},"bXb":{"i":[],"b":[]},"c89":{"m":["aUW<1>"]},"Hj":{"i":[],"b":[]},"blY":{"i":[],"b":[]},"c4l":{"i":[],"b":[]},"cgG":{"i":[],"b":[]},"eoc":{"i":[],"b":[]},"dqT":{"i":[],"b":[]},"edj":{"i":[],"b":[]},"aSS":{"i":[],"b":[]},"d5Z":{"i":[],"b":[]},"bhA":{"i":[],"b":[]},"ejS":{"X":[]},"bWl":{"i":[],"b":[]},"dw2":{"i":[],"b":[]},"edq":{"m":["bQP"]}}'))
var y=(function rtii(){var x=B.L
return{V:x("eS"),k:x("aX"),I:x("e2"),g:x("o<f>"),R:x("o<fM>"),v:x("o<eo>"),e:x("o<cF>"),c:x("o<dd>"),U:x("o<+(dM<m<k>>,jv)>"),j:x("o<d4<@>>"),f:x("o<LT>"),E:x("o<Ja>"),h:x("o<H7>"),D:x("o<to<en>>"),F:x("o<to<uB>>"),d:x("o<to<xb>>"),o:x("o<zX<l>>"),Z:x("o<zX<ek>>"),q:x("o<zX<el>>"),M:x("o<a_E>"),u:x("o<Pq>"),a:x("o<a7e>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),L:x("o<be?>"),Y:x("o<b(A)>"),r:x("al<fk>"),z:x("al<m<k>>"),K:x("al<c_n>"),t:x("al<br3>"),G:x("b2<wJ,r>"),w:x("eT"),W:x("en"),J:x("ew"),b:x("+(dM<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),C:x("h_"),P:x("to<en>"),cN:x("to<uB>"),bi:x("to<xb>"),bv:x("zX<l>"),dd:x("zX<ek>"),x:x("zX<el>"),aa:x("ef"),N:x("l"),B:x("ek"),A:x("el"),m:x("uB"),aG:x("xb"),aF:x("lE<l>"),O:x("aw<l>"),l:x("b"),Q:x("b(A)"),y:x("A"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),aI:x("~()")}})();(function constants(){I.clI=new B.af(16,6,12,6)
I.eVs=new E.bel(16,null,null)
I.eWM=new E.aKv(null,56,null)
I.fng=new A.c4l(!0,10,AK.kQ)
I.fnm=new A.Hj(Ar.x8,null)
I.fnt=new A.Hj(Ad.v6,AP.oS)
I.fnE=new A.Hj(Ae.rb,null)
I.fq3=new A.edj(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pdu","o9b",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.np3(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["5Uh7mbjBTB3/2fXXF4OljidVuFU="]=a.current})($__dart_deferred_initializers__);