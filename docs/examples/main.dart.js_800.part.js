((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,V,G,T,A3,D,O,A4,L,A5,P,W,A6,I,A7,A8,A9,Q,Aa,Ab,A_,X,Ac,Ad,Ae,A0,Af,R,Ag,U,S,Ah,Ai,Aj,Ak,A1,Al,N,H,M,Am,An,Ao,Ap,Aq,A={
nNb(d){var x,w,v,u,t=null,s=Q.we(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=B.d(new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
s=B.d(new D.e(s).aW(r),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aW(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.dS
break A}u=N.eR
break A}s=A.n6I(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),x,t,u,s)
x=d.a.c.b.b
v=B.d(new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).aW(p),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return B.a([s,A.n6I(t,t,v,B.d(new D.e(d.a.c.b.b).pX(o),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x)],y.z)},
ovz(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=B.d(new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(w).pg(x.gpy(),t),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=A.n6I(u,u,v,B.d(new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,x)
break A}return x},
nMR(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wc(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gl9()
s=Q.wd(s)
return B.h(B.a([E.Xc(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.afA(new E.bvm(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nMx(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.cO(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cN():m).b.r,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.cO(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cN():m).b.r,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wa(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bvx(n,m,new A.keW(d),new D.e(x.b.b).gl9(),Q.wb(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.Xc(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.afA(p,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
oyU(d){var x=null
return An.vG(B.J(x,x,x,B.tS(C.m,x,d.f,C.dZ,B.uK(),new A.lkT(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.lkU(d),y.H)},
oyu(d){return new A.le1(d)},
nOL(d){var x
d.e.fJ(M.ds)
x=d.a.c
new A.lfv().$1(x.c)
x.W()},
oyG(d){var x,w,v,u,t,s,r,q,p,o=null,n="Search tasks",m="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",l="Aufgaben durchsuchen",k=d.a.c,j=k.c,i=k.gjo(),h=J.hg(d.a.c.z.a[3])&&j.gne()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.aYk(B.a([E.Xd(E.xq(B.b6(F.aAW,o,o,o,o,o,o,o,o,o,o,o,o,o),k.gdU(),o,x,o),x),d.giB()],v),o,w)
t=new A.lgP()
w=d.a.c.b.b
x=new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l)
x=B.J(o,o,o,E.nrf(d.e,new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l),new A.lid(d)),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,x,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o)
w=A.oyd(d)
k=j.gj_()
s=d.a
if(k===0)k=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{k=s.c.b.b
k=new D.e(k).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(k).dI(j.gj_())+")"}w=E.l9(B.d(k,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,F.dDd,!1,o,w,!1)
k=d.a.c
s=k.e
r=B.b6(s?K.Tq:F.cI5,o,o,o,o,o,o,o,o,o,o,o,o,o)
k=k.b.b
k=B.a([x,A_.tq(w,o,o,8,E.l9(B.d(s?new D.e(k).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(k).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,r,!1,o,new A.lie(d),!1),8)],v)
if(j.gj_()>0){x=B.a([],v)
w=j.a
if(w!==L.fl)x.push(t.$2(new D.e(d.a.c.b.b).tk(w),new A.lif(d)))
for(w=j.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c4(s),new A.lig(d,s)))}for(w=j.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cW(s),new A.lih(d,s)))}k.push(A1.i3(x,M.av,8,8))}if(d.a.c.e)k.push(A.oxo(d))
x=d.a
if(h){w=B.b6(K.Tr,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=A.oyu(d)
p=E.a2p(B.a([E.l9(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,!1,o,q,!1)],v),w,r,K.B6,s)}else{w=B.b6(K.a9f,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=E.a2p(C.aC,w,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),K.B6,s)}x=d.a.c
if(x.y!==L.ep){k=B.aL(k,y.l)
k.push(d.jR(new A.lii(p)))
return E.n6G(A.afD(B.h(k,C.k,o,C.b,C.j,16,C.c),o,o,!0,u),x.gdU())}k=B.aL(k,y.l)
w=i.length
if(w===0)k.push(p)
else k.push(E.Xc(B.d(new D.e(d.a.c.b.b).oi(w),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))
return E.n6G(A.afD(Aq.t7(0,o,C.m,o,C.u,o,M.h5,o,o,o,!1,o,C.x,!1,B.a([new At.ob(B.h(k,C.k,o,C.b,C.j,16,C.c),o),Au.Je(new A.lij(i,d),i.length,o),Av.a08],v)),o,o,!1,u),x.gdU())},
oxo(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=y.N,k=A.nOg(d,T.fI(d.a.c.d,l)),j=d.a.c
j=B.J(m,m,m,E.eJG(m,B.d(new D.e(j.b.b).om(T.fI(j.d,l).a.a),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),K.Eo,m),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
x=d.a.c
w=y.p
x=H.bc(M.K,B.a([j,E.Kd(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,m,x.gol(),!1)],w),M.ax,C.y,M.K,8,8,m)
j=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=k.length,t=y.v,s=0;s<k.length;k.length===u||(0,B.H)(k),++s){r=k[s]
q=r.a
p=r.c
p.toString
o=d.a.c
n=B.my(l)
n.D(0,o.d)
v.push(new E.afM(q,new E.a2l(p,q,new T.lE(n,t).gaf(0)===0?m:r.b,m,m,m),m))}return B.h(B.a([x,E.nro(v,j)],w),C.k,m,C.b,C.j,8,C.c)},
oxB(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=T.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Hn(new A.bWk(x,q),q):new A.aSW(o.cW(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===I.ao?"\u060c ":" \xb7 "
t=E.wr(new B.a6(!0,o,q),new A.l8y(d,e),x,B.d(m+u+new D.e(v).hH(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q)
o=d.a.c
if(o.e)t=new B.cU(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.nri(t,B.a([new E.Nc(m,new A.l8z(d,n,e),!1),new E.Nc(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.l8A(d,n),!0)],y.o))
if(d.a.c.e)r=s
else{if(x){o=d.c
o.toString
o=E.cO(o)
if(o==null)o=$.cN()
m=d.c
m.toString
m=E.nr9(o.a,E.q5(m)+1)
o=m}else o=C.E
r=new B.aA(o,!0,H.C(B.a([H.R(s,1),new B.n(Ak.mh,A.oxM(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q),q)}if(!f)return r
p=d.c
p.toString
p=E.cO(p)
return new B.ad(new B.ah(q,q,new B.c6(C.p,C.p,new B.at((p==null?$.cN():p).a.ch,1,C.O,-1),C.p),q,q,q,q,C.V),C.cM,r,q)},
nOg(d,e){var x,w,v,u,t=null,s=e.gf6(e)&&J.n8(d.a.c.z.a[3],new A.l7u(e)).cJ(0,new A.l7v()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b6(s?F.cIq:K.FP,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.zi(x,new A.l7w(d,e,s),u,!1),new E.zi(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.l7x(d,e),B.b6(F.cIb,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.zi(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.l7y(d,e),B.b6(K.aAY,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.Z)},
oxM(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===I.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.n6D(new A.l8U(t+s+f),A.nOg(d,e),u)},
bpE(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bpE=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cH(),$async$bpE)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bpE,w)},
nOz(d,e){return A.bpE(d,e,new A.lfg(d,e))},
eiM(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$eiM=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.m9X(null,new A.leJ(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$eiM)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bpE(d,e,new A.leL(d,e,u)),$async$eiM)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$eiM,w)},
l9B(d){return A.oxX(d)},
oxX(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$l9B=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.m9X(new A.lc9(u,d),new A.lcb(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$l9B)
case 2:return B.ap(null,w)}})
return B.aq($async$l9B,w)},
oyd(d){return new A.ldI(d)},
oEQ(d){return new G.a5(new A.m2R(d),null)},
m9X(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.maR(x,i))
return E.o3f(e,g,v==null?C.aC:v,w,i)}return E.cr4(u,new A.maS(d,h,e,f,i),g,i)},
lqd(d,e,f){var x,w,v,u,t=null,s=E.Xc(B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.O(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.eHR(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
ozT(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.A)
for(x=y.D,w=0;w<2;++w){v=Aa.eL[w]
u=new D.e(d.a.c.b.b)
n.push(new E.uf(v,[u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],x))}t=E.n6L(q.gV4(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.aYk(B.a([d.giB()],y.p),s,q)
return A.afD(d.jR(new A.lwO(t,d,p)),s,1136,!0,q)},
nPe(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qf(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Xd(E.xq(B.b6(K.a9g,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lqK(d),v,x,v),x)
w=H.R(B.J(v,v,v,new B.a6(!0,new G.a5(new A.lqM(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return H.C(B.a([x,w,E.Xd(E.xq(B.b6(K.a9h,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lqN(d),v,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
ozh(a8,a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=a8.c
a7.toString
a7=E.cO(a7)
if(a7==null)a7=$.cN()
x=a8.c
x.toString
x=E.cO(x)
w=(x==null?$.cN():x).a
x=a8.a.c
v=x.Q
u=x.ml(v)
x=a8.c
x.toString
x=B.S(x,C.z)
x=x==null?a6:x.gR()
t=(x==null?C.w:x).Z(1)>=1.6
if(u.length===0)return E.a2p(C.aC,F.aCn,a6,K.B6,B.d(new D.e(a8.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))
x=a8.a.c.pt(v,a9)
s=y.p
r=B.a([],s)
for(q=a8.a.c.nj(v),p=q.length,a7=a7.b.x,o=w.cN,n=y.R,m=w.d3,l=0;l<q.length;q.length===p||(0,B.H)(q),++l){k=q[l]
j=new D.e(a8.a.c.b.b).ni(k)
if(t)i="\n"
else i=a8.a.c.b.b===I.ao?"\u060c ":" \xb7 "
h=a8.a.c
h=new D.e(h.b.b).aW(h.hq(v)[B.b5(k)-1])
i=B.a([new B.bP(i+h,a6,a6,C.a2,a6,a6,a6,a6,a6,a6,new B.aD(!0,m,a6,a6,a6,a6,a6,C.aF,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))],n)
h=B.a([],s)
for(g=C.d.gaO(u),f=new B.mb(g,new A.lpZ(k));f.B();){e=g.gF().a
d=e[4]
a0=a8.a.c.b.b
a1=D.aW(e[3],a0)
a0=new D.e(a0).fN(e[5])
a2=new D.e(a8.a.c.b.b).fN(e[1])
a3=a8.a.c
a4=a3.b.b===I.ao?"\u060c ":" \xb7 "
a3=a3.c4(e[4])
a5=t?"\n"+new D.e(a8.a.c.b.b).aW(e[1]-e[5]):""
e=t?a6:new B.N(new D.e(a8.a.c.b.b).aW(e[1]-e[5]),a6,a7.cC(o,V.a5),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6)
h.push(new E.Nb(new B.N(a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new B.N(a0+"\u2013"+a2+a4+a3+a5,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new A.Hn(new A.bm1(d,a6),a6),e,a6,a6,!1,a6))}r.push(new E.a2j(new B.N(a6,new B.bP(j,i,a6,C.a2,a6,a6,a6,a6,a6,a6,a6),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),B.h(h,C.k,a6,C.b,C.j,0,C.c),!1,a6,k,a6))}return E.nqT(r,x,K.eQP,!0,new A.lq_(a8,v))},
oAa(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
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
v.push(u===I.ao?I.cd[B.b5(o)-1]:new D.e(u).gcr()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.O(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Z())
r.push(new R.cF(l.a,l.b/60))}u=B.a([new R.dd(u,r)],y.c)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,E.nqV(v,180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
lqZ(d){var x=0,w=B.ar(y.H),v,u,t
var $async$lqZ=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.g)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.m9X(new A.lrA(u,d),new A.lrB(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$lqZ)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.mZP(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$lqZ,w)},
nPf(d){return new A.lrW(d)},
ozz(d){return new A.lse(d)},
lvO(d){var x=0,w=B.ar(y.H),v
var $async$lvO=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.cr4(null,new A.lwk(d),v,y.y),$async$lvO)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fd(I.bj)}return B.ap(null,w)}})
return B.aq($async$lvO,w)},
loT(d,e,f,g,h,i,j){return new A.lpF(e,f,i,d,h,g,j)},
ozF(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.cO(i)
if(i==null)i=$.cN()
x=y.Y
w=A.lqd(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.ltJ(d),new A.ltK(d,i.a.eJ)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.loT(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gD2(),new A.ltM(j),L.iw,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lqd(d,v,B.a([u,A.loT(d,t,new A.ltN(d),new A.ltO(j),Aw.xn,s,y.i),A.loT(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.ltP(),new A.ltQ(j),I.i7,j.b,y.aa),A.loT(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.ltR(d),new A.ltS(j),Ax.GQ,j.c,y.y)],x))
i=d.a.c.b.b
s=E.Xc(B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,E.nre(new A.ltT(d),5,60,5,new A.ltU(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),t/60)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lvD(P.et())
p=A.lqd(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.ltV(d,t),new A.ltX(d,t)],x))
o=A.lqd(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.ltY(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.afD(new G.a5(new A.ltZ(w,q,o,r,p,d),n),n,1136,!0,E.aYk(B.a([d.giB()],u),n,x))},
oFq(d,e,f){return E.n6O(d,new A.m3o(f),new R.ew(C.q.cs(e,60),C.q.a5(e,60),0))},
ngP(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gR()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===I.ao?"\u060c ":" \xb7 "
return x},
ekB(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
oCI(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.aYk(B.a([E.Xd(E.xq(B.b6(F.cIc,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gip(),x,w,x),w),new G.co(d.giB(),d.z)],y.p),x,v)
return A.afD(d.jR(new A.lN0(d)),x,1136,!0,v)},
oBg(d,e,f,g){var x=null,w=new A.lE4()
return B.h(B.a([w.$2(E.Xc(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.Xc(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))),w.$3$level(B.iy(e.xl(),d.x,x,x),f.xl(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oBS(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj6()
v=B.aM(w).l("aU<1>")
u=B.aL(new B.aU(w,new A.lGb(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.cO(w)
t=(w==null?$.cN():w).a
w=d.c
w.toString
w=E.cO(w)
s=(w==null?$.cN():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gR()
q=(w==null?C.w:w).Z(1)
w=new A.lFx(d,j,s,x,t)
v=d.a
if(x){p=v.c
o=new D.e(p.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft")
n=o
o=p
p=n}else{p=v.c
o=new D.e(p.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
n=o
o=p
p=n}p=B.d(p,l,l,l,l,l,l,l,l,l,l,l,l,l,l,l)
p=E.eJG(Ae.m7,p,K.P7,x?K.akg:K.akh)
o=o.b
if(x){v.toString
v=o.b
v=D.aW(i.b,v)}else{v.toString
v=new D.e(o.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")}o=x?t.cN:t.d3
m=y.p
o=B.a([new B.a7(C.F,l,l,p,l),B.d(v,L.jg,l,l,l,l,l,l,l,l,s.ch.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.c4(i.d)+A.ngP(d)+new D.e(d.a.c.b.b).on(j.a),l,l,l,l,l,l,l,l,l,s.r.u(t.d3),l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===I.lc&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).l3(r,v.cW(r.a[3])),l,l,l,l,l,l,l,l,l,s.r.u(t.d3),l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.r.u(t.d3),l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jw(C.eI)
k=O.lm(new A.lGc(w),d.a.c.a.e.$0(),k,y.k)}return new G.a5(new A.lGd(d,u,new A.lGn(x,d,q,u),x,E.afA(B.h(B.a([v,k],m),C.k,l,C.cU,C.j,8,C.c),Ac.lb,l,l,l)),L.iL)},
oCf(d){var x=$.dl(),w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
return new G.a5(new A.lIQ(d,d.a.c.jb(w),d.a.c.hq(w)),null)},
oBu(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.c4(e.d)
q=d.a.c.b.b
v=y.O
u=e.y
t=B.d(D.aW(e.b,q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
q=p===x?B.J(r,r,r,F.fnk,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(q).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cU(B.J(r,r,u,E.wr(new B.a6(!0,new A.Hn(new A.bWk(u,r),new G.aw("today-plan-lead-"+x,v)),r),new A.lEs(d,e),!1,s,t,q,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.aw("plan-"+x,v))},
mXH(d){var x=0,w=B.ar(y.l),v
var $async$mXH=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nYA(),$async$mXH)
case 3:v=new A.bQs(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mXH,w)},
njh(d){return A3.zF(new A.mbt(d),C.ac,null,C.ac,y.H)},
bZM:function bZM(d,e,f){this.c=d
this.d=e
this.a=f},
c_3:function c_3(){var _=this
_.e=_.d=$
_.c=_.a=null},
iDN:function iDN(d){this.a=d},
iDO:function iDO(d){this.a=d},
iEl:function iEl(d){this.a=d},
iEn:function iEn(d){this.a=d},
iJl:function iJl(d){this.a=d},
iIZ:function iIZ(d,e){this.a=d
this.b=e},
iJb:function iJb(){},
iGU:function iGU(d){this.a=d},
iGJ:function iGJ(d,e){this.a=d
this.b=e},
iGK:function iGK(d,e){this.a=d
this.b=e},
iGO:function iGO(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iEU:function iEU(d,e){this.a=d
this.b=e},
iEV:function iEV(d,e){this.a=d
this.b=e},
iGL:function iGL(d,e){this.a=d
this.b=e},
iGM:function iGM(d,e){this.a=d
this.b=e},
iGN:function iGN(d,e){this.a=d
this.b=e},
iGP:function iGP(d,e){this.a=d
this.b=e},
iGQ:function iGQ(d,e){this.a=d
this.b=e},
iGR:function iGR(d){this.a=d},
keW:function keW(d){this.a=d},
lkU:function lkU(d){this.a=d},
lkT:function lkT(d){this.a=d},
lkq:function lkq(d){this.a=d},
lkb:function lkb(d){this.a=d},
ljY:function ljY(d){this.a=d},
ljA:function ljA(d){this.a=d},
ljz:function ljz(d,e){this.a=d
this.b=e},
ljx:function ljx(){},
ljw:function ljw(d,e){this.a=d
this.b=e},
liH:function liH(d,e){this.a=d
this.b=e},
ljy:function ljy(d){this.a=d},
le1:function le1(d){this.a=d},
lfv:function lfv(){},
lgP:function lgP(){},
lgU:function lgU(d){this.a=d},
lid:function lid(d){this.a=d},
lgD:function lgD(d){this.a=d},
lie:function lie(d){this.a=d},
lif:function lif(d){this.a=d},
lgC:function lgC(){},
lig:function lig(d,e){this.a=d
this.b=e},
lgB:function lgB(d){this.a=d},
lih:function lih(d,e){this.a=d
this.b=e},
lgA:function lgA(d){this.a=d},
lii:function lii(d){this.a=d},
lij:function lij(d,e){this.a=d
this.b=e},
l8y:function l8y(d,e){this.a=d
this.b=e},
l8z:function l8z(d,e,f){this.a=d
this.b=e
this.c=f},
l84:function l84(d,e,f){this.a=d
this.b=e
this.c=f},
l8A:function l8A(d,e){this.a=d
this.b=e},
l7u:function l7u(d){this.a=d},
l7v:function l7v(){},
l7w:function l7w(d,e,f){this.a=d
this.b=e
this.c=f},
l70:function l70(d,e,f){this.a=d
this.b=e
this.c=f},
l7x:function l7x(d,e){this.a=d
this.b=e},
l7y:function l7y(d,e){this.a=d
this.b=e},
l8U:function l8U(d){this.a=d},
lfg:function lfg(d,e){this.a=d
this.b=e},
lf4:function lf4(d,e){this.a=d
this.b=e},
leJ:function leJ(d){this.a=d},
lew:function lew(d,e){this.a=d
this.b=e},
leL:function leL(d,e,f){this.a=d
this.b=e
this.c=f},
ldI:function ldI(d){this.a=d},
lcb:function lcb(d,e){this.a=d
this.b=e},
lbO:function lbO(d,e){this.a=d
this.b=e},
lbj:function lbj(d,e,f){this.a=d
this.b=e
this.c=f},
laK:function laK(d,e){this.a=d
this.b=e},
la0:function la0(d,e){this.a=d
this.b=e},
laL:function laL(d,e){this.a=d
this.b=e},
l9Z:function l9Z(d,e){this.a=d
this.b=e},
laM:function laM(d,e){this.a=d
this.b=e},
l9Y:function l9Y(d,e){this.a=d
this.b=e},
laN:function laN(d,e){this.a=d
this.b=e},
l9X:function l9X(d,e){this.a=d
this.b=e},
lc9:function lc9(d,e){this.a=d
this.b=e},
lbQ:function lbQ(d,e){this.a=d
this.b=e},
lbR:function lbR(d,e,f){this.a=d
this.b=e
this.c=f},
lbk:function lbk(d){this.a=d},
m2R:function m2R(d){this.a=d},
maR:function maR(d,e){this.a=d
this.b=e},
maS:function maS(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mal:function mal(d,e){this.a=d
this.b=e},
mam:function mam(d){this.a=d},
lwO:function lwO(d,e,f){this.a=d
this.b=e
this.c=f},
lwt:function lwt(d,e,f){this.a=d
this.b=e
this.c=f},
lqK:function lqK(d){this.a=d},
lqM:function lqM(d,e){this.a=d
this.b=e},
lqN:function lqN(d){this.a=d},
lq_:function lq_(d,e){this.a=d
this.b=e},
lpZ:function lpZ(d){this.a=d},
lrW:function lrW(d){this.a=d},
lrB:function lrB(d,e){this.a=d
this.b=e},
lrA:function lrA(d,e){this.a=d
this.b=e},
lra:function lra(d,e){this.a=d
this.b=e},
lse:function lse(d){this.a=d},
lwk:function lwk(d){this.a=d},
lw0:function lw0(d){this.a=d},
lw2:function lw2(d){this.a=d},
lpF:function lpF(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lpo:function lpo(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lpa:function lpa(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lp_:function lp_(d,e){this.a=d
this.b=e},
lp9:function lp9(d,e,f){this.a=d
this.b=e
this.c=f},
lp0:function lp0(d,e){this.a=d
this.b=e},
ltJ:function ltJ(d){this.a=d},
ltK:function ltK(d,e){this.a=d
this.b=e},
ltM:function ltM(d){this.a=d},
lti:function lti(d,e){this.a=d
this.b=e},
ltN:function ltN(d){this.a=d},
ltO:function ltO(d){this.a=d},
lth:function lth(d,e){this.a=d
this.b=e},
ltP:function ltP(){},
ltQ:function ltQ(d){this.a=d},
ltg:function ltg(d,e){this.a=d
this.b=e},
ltR:function ltR(d){this.a=d},
ltS:function ltS(d){this.a=d},
ltf:function ltf(d,e){this.a=d
this.b=e},
ltT:function ltT(d){this.a=d},
ltU:function ltU(d){this.a=d},
lte:function lte(d,e){this.a=d
this.b=e},
lvD:function lvD(d){this.a=d},
ltV:function ltV(d,e){this.a=d
this.b=e},
ltX:function ltX(d,e){this.a=d
this.b=e},
ltY:function ltY(d){this.a=d},
ltZ:function ltZ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aV2:function aV2(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c8g:function c8g(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jFo:function jFo(d){this.a=d},
jFf:function jFf(d,e){this.a=d
this.b=e},
aTL:function aTL(d,e){this.c=d
this.a=e},
c_w:function c_w(){this.d=$
this.c=this.a=null},
iMk:function iMk(d){this.a=d},
iM0:function iM0(d){this.a=d},
iLx:function iLx(d,e){this.a=d
this.b=e},
iM2:function iM2(d){this.a=d},
iLw:function iLw(d,e){this.a=d
this.b=e},
iM3:function iM3(d){this.a=d},
iLu:function iLu(d,e){this.a=d
this.b=e},
m3o:function m3o(d){this.a=d},
lN0:function lN0(d){this.a=d},
lM1:function lM1(d){this.a=d},
lLs:function lLs(d){this.a=d},
lLt:function lLt(d,e){this.a=d
this.b=e},
lLu:function lLu(d,e){this.a=d
this.b=e},
lK1:function lK1(){},
lK2:function lK2(d){this.a=d},
lLv:function lLv(d){this.a=d},
lLw:function lLw(d,e){this.a=d
this.b=e},
lLx:function lLx(d){this.a=d},
lK0:function lK0(d){this.a=d},
lLy:function lLy(d){this.a=d},
lLz:function lLz(d,e){this.a=d
this.b=e},
lK_:function lK_(d,e){this.a=d
this.b=e},
lLA:function lLA(d,e){this.a=d
this.b=e},
lLC:function lLC(d,e,f){this.a=d
this.b=e
this.c=f},
lJY:function lJY(d){this.a=d},
lJZ:function lJZ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lMl:function lMl(){},
lE4:function lE4(){},
lGb:function lGb(d){this.a=d},
lGn:function lGn(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGZ:function lGZ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lGN:function lGN(d){this.a=d},
lGO:function lGO(d,e){this.a=d
this.b=e},
lFx:function lFx(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lGc:function lGc(d){this.a=d},
lGd:function lGd(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lIQ:function lIQ(d,e,f){this.a=d
this.b=e
this.c=f},
lIG:function lIG(d){this.a=d},
lIy:function lIy(d){this.a=d},
lEs:function lEs(d,e){this.a=d
this.b=e},
Hn:function Hn(d,e){this.c=d
this.a=e},
bm1:function bm1(d,e){this.c=d
this.a=e},
jMc:function jMc(d){this.a=d},
dGD:function dGD(d){this.a=d},
bWk:function bWk(d,e){this.c=d
this.a=e},
cgK:function cgK(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
VK:function VK(d,e,f){this.c=d
this.e=e
this.a=f},
eoe:function eoe(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lU0:function lU0(){},
dr_:function dr_(d,e,f){this.c=d
this.d=e
this.a=f},
iwu:function iwu(d,e){this.a=d
this.b=e},
brb:function brb(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lZN:function lZN(){},
lZv:function lZv(d){this.a=d},
lZa:function lZa(d){this.a=d},
lZb:function lZb(d){this.a=d},
lZc:function lZc(d){this.a=d},
m_t:function m_t(d,e){this.a=d
this.b=e},
lY6:function lY6(d){this.a=d},
lXP:function lXP(d){this.a=d},
lXR:function lXR(d){this.a=d},
lXQ:function lXQ(d){this.a=d},
edk:function edk(d){this.a=d},
aSW:function aSW(d,e){this.d=d
this.a=e},
dw3:function dw3(d,e){this.c=d
this.a=e},
bQs:function bQs(d,e){this.c=d
this.a=e},
ed1:function ed1(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kMB:function kMB(d){this.a=d},
kMC:function kMC(d){this.a=d},
kMD:function kMD(d){this.a=d},
kMz:function kMz(d){this.a=d},
kMA:function kMA(d){this.a=d},
kMy:function kMy(d,e){this.a=d
this.b=e},
kMx:function kMx(d){this.a=d},
kMw:function kMw(d){this.a=d},
mbt:function mbt(d){this.a=d},
cll:function cll(d,e){this.c=d
this.a=e},
nr4(d){return new E.bvo(d,null)},
n6I(d,e,f,g,h,i){return new E.R0(i,f,g,d,h,!0,e,null,null,null)},
afD(d,e,f,g,h){return new E.R_(d,h,e,g,f,null)}},F,E,K,Ar,Y,A2,Z,As,At,Au,Av,Aw,Ax,Ay,Az
J=c[1]
B=c[0]
C=c[2]
V=c[371]
G=c[361]
T=c[360]
A3=c[354]
D=c[245]
O=c[240]
A4=c[185]
L=c[989]
A5=c[326]
P=c[192]
W=c[279]
A6=c[221]
I=c[986]
A7=c[562]
A8=c[352]
A9=c[456]
Q=c[220]
Aa=c[992]
Ab=c[284]
A_=c[178]
X=c[210]
Ac=c[1021]
Ad=c[355]
Ae=c[1019]
A0=c[1020]
Af=c[997]
R=c[347]
Ag=c[171]
U=c[330]
S=c[372]
Ah=c[995]
Ai=c[1042]
Aj=c[254]
Ak=c[624]
A1=c[308]
Al=c[209]
N=c[364]
H=c[359]
M=c[381]
Am=c[275]
An=c[236]
Ao=c[228]
Ap=c[201]
Aq=c[320]
A=a.updateHolder(c[33],A)
F=c[1036]
E=c[59]
K=c[547]
Ar=c[1037]
Y=c[1038]
A2=c[1041]
Z=c[1039]
As=c[1040]
At=c[218]
Au=c[163]
Av=c[1043]
Aw=c[1044]
Ax=c[1045]
Ay=c[173]
Az=c[1000]
A.bZM.prototype={
p(){return new A.c_3()}}
A.c_3.prototype={
gec(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new H.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
giP(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new H.cC(new B.dD(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.gec(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giP()
x.k1$=w
x.id$=0
this.S()},
ci1(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.a2p(C.aC,F.dCf,v,K.B6,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cO(u)
if(x==null)x=$.cN()
u=w.a
return new O.qI(u.c.a.c,u.d,new A.iDN(x),new A.iDO(w),L.lt,v)},
ci2(){return new Al.t6(new A.iEl(this),new A.iEn(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cH(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJl(this),null,this.a.c.a.c,null)}}
A.aV2.prototype={
p(){return new A.c8g(this.$ti.l("c8g<1>"))}}
A.c8g.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nrd(t,w.e,new A.jFo(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aTL.prototype={
p(){return new A.c_w()}}
A.c_w.prototype={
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
h(d){return new B.bv(new A.iMk(this),null,this.gc_(),null)}}
A.Hn.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,Ar.La),null,null),24,null)}}
A.bm1.prototype={
h(d){var x,w,v=E.cO(d)
if(v==null)v=$.cN()
x=C.d.eh(I.bh,new A.jMc(this))
w=x<0?0:x
return B.b9(new B.aA(E.brY(v.a,w),!0,null,null),12,null)}}
A.dGD.prototype={
h(d){var x=null,w=E.cO(d)
if(w==null)w=$.cN()
return B.b9(new B.ad(new H.bl(w.a.co,x,x,x,new B.lJ(0,C.p)),C.S,x,x),10,x)}}
A.bWk.prototype={
h(d){var x,w,v=null,u=E.cO(d),t=(u==null?$.cN():u).a
u=this.c
x=u?t.ry:v
w=u?v:Ab.e3(t.ry,-1,C.O,1)
u=u?new E.bvf(!0,t.R8,v,v):v
return B.b9(new B.ad(new B.ah(x,v,w,C.yk,v,v,v,C.V),C.S,u,v),16,v)}}
A.cgK.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.cO(d)
if(q==null)q=$.cN()
x=q.b
w=s.d
v=s.e
u=q.a.d3
t=y.p
return E.afA(new B.a6(!0,B.h(B.a([H.C(B.a([B.b6(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new H.au(1,C.R,B.d(w,r,r,r,r,r,r,r,r,r,x.a.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.CW.d5(V.a5),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),r),r,s.f,w+", "+v,r)}}
A.VK.prototype={
xm(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.O(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Z())
r.push(t.b.$1(t.a<x.length-1))}return E.eHR(r,null,s)},
xl(){return this.xm(!0)},
h(d){var x=null
return B.h(B.a([E.Xc(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),this.xm(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.eoe.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cO(a8)
if(a7==null)a7=$.cN()
x=a7.a
w=$.dl()
v=B.U(B.an(w),B.av(w),B.aF(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.q.cs(C.d.aM(u,480,new A.lU0())+479,480)*480
s=this.c
r=a7.b.a
q=x.d3
p=B.d(s.aW(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r.u(q),a6,a6,a6,a6,a6)
o=y.p
n=B.a([],o)
for(u=G.a_(u,0,y.S),m=J.O(u.a),u=u.b,l=new G.a0(m,u),k=y.O,j=this.e,i=x.cN,h=s.a===I.ao,g=w.a,f=w.b,w=w.c;l.B();){e=l.c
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
a4=(h?I.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1])[0]}else{a4=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a4=h?I.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1]}a5=B.U(B.an(v),B.av(v),B.aF(v)+d,0,0,0,0)
a2=B.h(B.a([new H.bn(1,C.a8,new A.dr_(a0/t,a3,new G.aw("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.yz(a5.a===g&&a5.b===f&&a5.c===w?i:q,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new G.aw("today-day-label-"+a2,k))],o),C.h,a6,C.b,C.j,8,C.c)
n.push(new H.bn(1,C.a8,new B.dh(new B.fZ(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.afA(B.h(B.a([p,H.R(H.C(n,C.k,Y.AG,C.b,C.j,0,a6,a6),1)],o),C.k,a6,C.b,C.j,4,C.c),L.iM,a6,a6,a6)}}
A.dr_.prototype={
h(d){var x=E.cO(d)
return new G.a5(new A.iwu(this,(x==null?$.cN():x).a),null)}}
A.brb.prototype={
gfi(){var x=this.d
return x===$?this.d=A4.zI(new A.lZN()):x},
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
return B.ae(E.cr4(null,new A.lZv(r),p,y.y),$async$cH)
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
bv(d){return this.bmb(d)},
bmb(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cGC(d)},
cGC(d){var x=0,w=B.ar(y.H),v=this,u,t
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
if(w.f)if(!x.r)if(w.r===I.d7){w=w.as
w=(w==null?null:w.ghS())===!0&&x.a.c.jz()}else w=v
else w=v
else w=v
if(w){A6.wp()
w=x.gfi()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.mZP(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eb(){var x=0,w=B.ar(y.H),v=this,u
var $async$eb=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(I.bj),$async$eb)
case 2:if(v.c!=null&&v.a.c.r===I.bj){u=v.a.c
u.fd(I.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$eb,w)},
i5(){var x,w,v,u,t,s,r,q=this,p=q.a.c
if(!p.f||q.r||p.CW!=null)return
x=q.c
x.toString
p=new D.e(p.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.K)
for(v=0;v<4;++v){u=I.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new E.Ke([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],new A.m_t(q,u),null,C.ap))}w.push(new E.Ke(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.nPf(q),null,C.ap))
w.push(new E.Ke(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.gip(),null,C.ap))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.et()
w.push(new E.Ke(t,q.gi9(),W.id(s,new B.cG(C.cT,!P.et(),!1,!1,r,C.aO),!0),C.ap))}E.o3g(x,w,p)},
giB(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Xd(E.xq(B.b6(K.Tr,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+W.id(w,new B.cG(C.f8,!P.et(),!1,!1,v,C.aO),!0)
v=E.Xd(E.xq(B.b6(F.cIk,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,v,t),v)
r=v}return r},
jR(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a2p(B.a([E.l9(B.d(R.T(v).ghP(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dD1,!1,t,s.gdU(),!1)],y.p),t,x,K.P6,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(F.bk7)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bv(new A.lY6(this),null,this.a.c,null)}}
A.edk.prototype={
h(d){var x,w=null,v=E.cO(d)
if(v==null)v=$.cN()
x=v.a
return B.J(w,w,w,H.C(B.a([B.b9(new B.aA(x.x1,!0,B.Q(B.b6(F.cIu,w,w,x.RG,w,w,w,w,w,w,w,20,w,w),w,w),w),32,w),new H.au(1,C.R,B.d("Stint",w,w,w,w,w,w,w,w,w,v.b.at,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aSW.prototype={
h(d){var x=null
return new B.a6(!0,new E.X7(this.d,x,36,x,x),x)}}
A.dw3.prototype={
h(d){var x=null,w=E.cO(d)
if(w==null)w=$.cN()
return B.J(x,x,x,new B.n(A7.ei,B.d(this.c,x,x,x,x,x,x,x,x,x,w.b.r.u(w.a.eJ),x,x,x,x,x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.bQs.prototype={
p(){return new A.ed1(new B.al(null,y.t))}}
A.ed1.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oF()
w=O.uy(x,v.a.c,$.o9c())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bv(new A.kMB(this),null,this.gfw().b,null)}}
A.cll.prototype={
p(){var x=null,w=y.J
return new A.brb(new H.cC(M.bv,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["Nb(A)","~(k0)","A(ha)","QY(c)","~()","eH(c,D)","a5()","~(ew?)","bX<~>()","aYz()","R_(c)","afC(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j5))","b8(c,cC,~()?)","co(c,x)","k9<a8?>(c,b?)","afM(c,~(),A)","aYv(c)","fg(c)","~(el)","~(ek)","hu(c,D)","a5(c,b?)","ho(c,b?)","aTL(c)","ka<l>(c,D)","~(eS)","l(ef)","~(ef)","l(r,ff)","VK(c,iF<aX>)","Xb<~>(b(c))","a2r(b)","afz(c,b?)","R1(dB)","~(Y<en>)"])
A.iDN.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.a.u(w.a.d3),C.a1,x,x,x,x)},
$S:59}
A.iDO.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?N.cf:N.eZ
x=v.cW(x)
v=t[0]
return E.ocP(null,e.c,x,w,t[3],u,v)},
$S:z+11}
A.iEl.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iEn.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.C(B.a([H.R(E.a2q(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.xq(F.dDr,f,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+12}
A.iJl.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iIZ(x,v),null,v,null)},
$S:11}
A.iIZ.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="Task details",a0="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a1="Estimate (minutes)",a2="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a3="Sch\xe4tzung (Minuten)",a4="Priority",a5="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a6="Priorit\xe4t",a7=this.a,a8=this.b,a9=a7.a.c.a.c.jG(a8.b.a),b0=a7.a.c.a.c,b1=b0.x===I.h7,b2=a8.b,b3=a8.c?a8.jl(new D.e(b0.b.b)):C.dE,b4=new A.iJb()
b0=a7.a
x=b0.c
w=E.aYk(C.aC,a7.giv(),B.d(new D.e(x.a.c.b.b).j(d,a0,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e))
if(b1){x=a7.ci2()
v=x
x=b0
b0=v}else{b0=x.c
b0.toString
x=P.et()
x=W.id(b0,new B.cG(C.cT,!P.et(),!1,!1,x,C.aO),!0)
b0=a8.ghS()?a7.a.c.gi9():e
u=a7.a
x=E.Xd(E.E6(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),F.dCz,!1,e,b0,!1),x)
b0=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(d,a0,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.B
q=y.p
s=B.a([E.n6L(x.gV3(),t,B.a([new E.uf(I.xY,new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),r),new E.uf(I.h7,new D.e(u).pH(a9.length),r)],y.V),s,y.m)],q)
if(b1)s.push(a7.ci1())
else{x=E.eJG(e,B.d(b2.a,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),K.P7,e)
u=new D.e(a7.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a2q(e,!1,a7.gec(),!0,e,b3.v(0,"title"),e,e,e,e,e,e,e,u,e,1,e,!1,new A.iGJ(a7,a8),e,e,e,e,e,e)
t=new D.e(a7.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a2q(e,!1,a7.giP(),!0,e,e,e,e,e,e,e,e,e,t,e,7,3,!1,new A.iGK(a7,a8),e,e,e,e,e,e)
r=$.dl()
p=new D.e(a7.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
o=B.U(2020,1,1,0,0,0,0)
n=B.U(2040,12,31,0,0,0,0)
n=E.nr0(r,b3.v(0,"due"),o,p,n,a8.gqF(),b2.f)
p=new D.e(a7.a.c.a.c.b.b).j(a1,a2,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a3)
o=b3.v(0,"estimate")
r=C.q.G(b2.r,5,480)
o=b4.$3$error(p,new B.a7(C.F,e,e,new B.u(220,e,E.nra(480,5,new A.iGL(a8,b2),new D.e(a7.a.c.a.c.b.b).j(a1,a2,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a3),5,r),e),e),o)
r=a7.a.c.a.c.b.b
p=new D.e(r).j(a4,a5,"\u512a\u5148\u5ea6",a6)
r=new D.e(r).j(a4,a5,"\u512a\u5148\u5ea6",a6)
m=y.W
l=B.cs([b2.w],m)
k=B.a([],y.u)
for(j=y.C,i=0;i<3;++i){h=L.j3[i]
g=new D.e(a7.a.c.a.c.b.b)
k.push(new E.uf(h,[g.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),g.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),g.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][h.a],j))}r=b4.$2(p,E.n6H(!0,new A.iGM(a8,b2),k,l,r,m))
p=new D.e(a7.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
m=B.a([],q)
for(l=b2.x.a,i=0;i<3;++i){f=I.hP[i]
k=new D.e(a7.a.c.a.c.b.b)
m.push(new E.bve(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][f.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),l.k(0,f),new A.iGN(a8,f),e))}p=b4.$2(p,new B.a7(C.F,e,e,A1.i3(m,M.av,8,8),e))
m=a7.a.c.a.c.b.b
l=b2.z
q=B.a([new B.a7(C.F,e,e,x,e),u,t,new G.a5(new A.iGO(a7,b3,b2,a8),e),n,o,r,p,new B.a7(C.F,e,e,E.eGN(e,B.d(new D.e(m).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new A.iGP(a8,b2),e,!1,b2.y),e),new B.a7(C.F,e,e,E.nrj(new D.e(m).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),new A.iGQ(a8,b2),e,l),e)],q)
if(l){x=b2.Q
q.push(new B.a7(C.F,e,e,E.n6O(new D.e(a7.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.iGR(a8),new R.ew(C.q.cs(x,60),C.q.a5(x,60),0)),e))}C.d.D(s,q)}return H.pL(!1,A.afD(B.h(s,C.k,e,C.b,C.j,24,C.c),b0,672,!0,w),new A.iGU(a7),y.X)},
$S:z+14}
A.iJb.prototype={
$3$error(d,e,f){var x=null
return E.HT(e,x,!0,x,f,x,x,x,x,d,x)},
$2(d,e){return this.$3$error(d,e,null)},
$S:345}
A.iGU.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iGJ.prototype={
$1(d){return this.b.oS(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGK.prototype={
$1(d){return this.b.oO(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iGO.prototype={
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
for(p=0;p<3;++p)q.push(I.bh[p].a)
o=m.d
n=y.N
q=E.n6A(x.a.c.a.c.gkX(),t,l,v,new A.iEU(o,s),q,s.d,n)
v=new D.e(x.a.c.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=u.v(0,"assignee")
t=new D.e(x.a.c.a.c.b.b).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
r=B.a([],r)
for(p=0;p<5;++p)r.push(I.bT[p].a)
return H.bc(M.K,B.a([new B.u(k,l,q,l),new B.u(k,l,E.n6A(x.a.c.a.c.gkU(),u,t,v,new A.iEV(o,s),r,s.e,n),l)],y.p),M.av,C.y,M.K,24,16,l)},
$S:z+5}
A.iEU.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iEV.prototype={
$1(d){var x=this.a
x.b=this.b.ox(d)
x.W()
return null},
$S:1}
A.iGL.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oy(C.i.a2(d))
x.W()}},
$S:92}
A.iGM.prototype={
$1(d){var x=this.a
x.b=this.b.oB(d.gai(d))
x.W()
return null},
$S:z+34}
A.iGN.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iGP.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:22}
A.iGQ.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iGR.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=x.b.oD(d.a*60+d.b)
x.W()}},
$S:z+7}
A.keW.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d))},
$S:4}
A.lkU.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iS()},
$S:96}
A.lkT.prototype={
$1(d){return A.njh(new A.lkq(this.a))},
$S:103}
A.lkq.prototype={
$1(d){var x=this.a
return new B.bv(new A.lkb(x),null,x.a.c,null)},
$S:136}
A.lkb.prototype={
$2(d,e){return new G.a5(new A.ljY(this.a),null)},
$S:z+21}
A.ljY.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.ljw(w,x),new A.ljx(),new A.ljy(w),new A.ljz(w,x),462,new A.ljA(w),v,null,y.N)},
$S:z+24}
A.ljA.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:63}
A.ljz.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oyG(x),this.b)},
$S:7}
A.ljx.prototype={
$1(d){return E.n6E(d,null,y.H)},
$S:z+30}
A.ljw.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.liH(e,x),null),this.b)},
$S:88}
A.liH.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bZM(this.b,x,new G.aw(x,y.O))}return x},
$S:9}
A.ljy.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.aYk(C.aC,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.ep&&t.gjo().length!==0
x=B.b6(F.cIt,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.afD(A.oEQ(Am.oY(E.a2p(C.aC,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),K.B6,w),!1,!1,!1,t)),v,v,!1,s)},
$S:z+10}
A.le1.prototype={
$0(){return A.nOL(this.a)},
$S:0}
A.lfv.prototype={
$1(d){return d.lm()},
$S:z+1}
A.lgP.prototype={
$2(d,e){var x=null
return E.nqW(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lgU(e),!0)},
$S:300}
A.lgU.prototype={
$1(d){return this.a.$0()},
$S:3}
A.lid.prototype={
$1(d){var x=this.a.a.c
new A.lgD(d).$1(x.c)
x.W()
return null},
$S:1}
A.lgD.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.lie.prototype={
$0(){return this.a.a.c.oV()},
$S:0}
A.lif.prototype={
$0(){var x=this.a.a.c
new A.lgC().$1(x.c)
x.W()
return null},
$S:0}
A.lgC.prototype={
$1(d){return d.a=L.fl},
$S:z+1}
A.lig.prototype={
$0(){var x=this.a.a.c
new A.lgB(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lgB.prototype={
$1(d){return d.d=d.d.dW(B.cs([this.a],y.X))},
$S:z+1}
A.lih.prototype={
$0(){var x=this.a.a.c
new A.lgA(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lgA.prototype={
$1(d){return d.e=d.e.dW(B.cs([this.a],y.X))},
$S:z+1}
A.lii.prototype={
$0(){return this.a},
$S:z+9}
A.lij.prototype={
$2(d,e){var x=this.a,w=x[e]
return new G.co(A.oxB(this.b,w,e<x.length-1),new G.aw("task-frame-row-"+w.a,y.O))},
$S:z+13}
A.l8y.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l8z.prototype={
$0(){var x=this.a,w=this.b
return A.bpE(x,w,new A.l84(x,w,this.c))},
$S:0}
A.l84.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c.y)},
$S:0}
A.l8A.prototype={
$0(){return A.nOz(this.a,this.b)},
$S:0}
A.l7u.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.l7v.prototype={
$1(d){return d.y},
$S:z+2}
A.l7w.prototype={
$0(){var x=this.a,w=this.b
return A.bpE(x,w,new A.l70(x,w,this.c))},
$S:0}
A.l70.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.l7x.prototype={
$0(){return A.eiM(this.a,this.b)},
$S:0}
A.l7y.prototype={
$0(){return A.nOz(this.a,this.b)},
$S:0}
A.l8U.prototype={
$3(d,e,f){var x=this.a
return E.Xd(E.xq(F.dCq,e,null,x,null),x)},
$S:z+15}
A.lfg.prototype={
$0(){var x=this.a,w=x.a.c.oG(this.b),v=x.gfi(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.mZP(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lf4(x,w))},
$S:0}
A.lf4.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oQ(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.leJ.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=I.bh[w]
t.push(new E.Nb(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Hn(new A.bm1(v.a,u),u),u,u,new A.lew(d,v),!1,u))}return E.eHR(t,u,u)},
$S:z+16}
A.lew.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.leL.prototype={
$0(){return this.a.a.c.ov(this.b,this.c)},
$S:0}
A.ldI.prototype={
$0(){return A.l9B(this.a)},
$S:10}
A.lcb.prototype={
$1(d){return new Aj.fg(new A.lbO(this.a,this.b),null)},
$S:z+17}
A.lbO.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lbj(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:121}
A.lbj.prototype={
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
r=B.a([],y.G)
for(q=y.j,p=0;p<3;++p){o=L.iV[p]
n=new D.e(x.a.c.b.b)
r.push(new E.zj(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.eJb(r,u,new A.laK(t,q),s,y.b3)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.E)
for(m=y.d,p=0;p<3;++p){o=L.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.zj(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.eJb(n,u,new A.laL(t,q),r,y.cL)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(I.bh[p].a)
l=x.a.c
k=y.N
m=E.n6z(j,j,l.gkX(),r,new A.laM(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(I.bT[p].a)
return H.bc(M.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n6z(j,j,x.a.c.gkU(),l,new A.laN(t,q),n,j,t.d,k),j)],y.p),M.av,C.y,M.K,16,24,j)},
$S:z+5}
A.laK.prototype={
$1(d){return this.b.$1(new A.la0(this.a,d))},
$S:z+18}
A.la0.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.laL.prototype={
$1(d){return this.b.$1(new A.l9Z(this.a,d))},
$S:z+19}
A.l9Z.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.laM.prototype={
$1(d){return this.b.$1(new A.l9Y(this.a,d))},
$S:17}
A.l9Y.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.laN.prototype={
$1(d){return this.b.$1(new A.l9X(this.a,d))},
$S:17}
A.l9X.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.lc9.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Kd(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lbQ(w,d),!1),E.E6(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lbR(this.a,w,d),!1)],y.p)},
$S:187}
A.lbQ.prototype={
$0(){A.nOL(this.a)
this.b.$0()},
$S:0}
A.lbR.prototype={
$0(){var x=this.b.a.c
new A.lbk(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lbk.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.m2R.prototype={
$2(d,e){var x=null
return H.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+20}
A.maR.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.maS.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mal(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qd(r,v.gaf(r)-1))
w.push(E.Kd(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,t,new A.mam(d),!1))
if(v.gf6(r))w.push(v.gb5(r))
return E.bvk(w,x,s)},
$S:z+3}
A.mal.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mam.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lwO.prototype={
$0(){return new G.a5(new A.lwt(this.a,this.b,this.c),null)},
$S:z+6}
A.lwt.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(H.C(B.a([H.R(i,1),new B.u(280,n,A.nPe(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nPe(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.cO(m)
x=(m==null?$.cN():m).b
m=h.c
m.toString
m=E.cO(m)
if(m==null)m=$.cN()
i=h.a.c
w=i.jb(i.Q)
i=h.a.c
v=i.b.e
u=Ao.vc(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gR()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn4()
q=E.nr3(n,s,n,u.b,n,new D.e(i).ps(w,v),160*C.i.G(t,1,1.6),u.a,r)
m=m.a.d3
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.a.u(m),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aW(v),n,n,n,n,n,n,n,n,n,x.ch,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oU(w,v),n,n,n,n,n,n,n,n,n,x.r.u(m),n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(H.C(B.a([q,H.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oAa(h,h.a.c.Q))
i=A.nPf(h)
m.push(E.E6(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),K.a9P,!1,n,i,!1))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.ozh(h,l)
m=l?H.C(B.a([H.R(m,2),H.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.ovz(h)
if(m==null){m=B.a([new X.hI(A.nNb(h),150,8,n),A.nMR(h)],k)
if(o!=null)m.push(o)
m.push(A.nMx(h,220))}else{i=B.aL(A.nNb(h),y.l)
if(o!=null)i.push(o)
m=B.a([new X.hI(i,150,8,n),new X.hI(B.a([A.nMR(h),A.nMx(h,Math.max(220,m*7/12-43))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lqK.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lqM.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cO(p)
x=(p==null?$.cN():p).b.a
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gR()
t=Ap.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oY(q.Q,!0)
return B.d(t<=e.b?p:C.A.k8(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:97}
A.lqN.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lq_.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d.o5(0,y.k))
x.W()
return null},
$S:1540}
A.lpZ.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:91}
A.lrW.prototype={
$0(){return A.lqZ(this.a)},
$S:10}
A.lrB.prototype={
$1(d){return new A.aTL(this.a.a.c,this.b)},
$S:z+23}
A.lrA.prototype={
$1(d){var x=null
return B.a([E.E6(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.a9P,!1,x,new A.lra(this.a,d),!1)],y.p)},
$S:199}
A.lra.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ot(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lse.prototype={
$0(){return A.lvO(this.a)},
$S:10}
A.lwk.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bvk(B.a([E.Kd(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lw0(d),!1),E.E6(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lw2(d),!1)],y.p),x,v)},
$S:z+3}
A.lw0.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lw2.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lpF.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t)
return B.J(w,!0,w,E.wr(w,new A.lpo(t,x.d,v,x.e,u,x.f,x.r),!1,w,B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,u.$1(t)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:222}
A.lpo.prototype={
$0(){return this.blk()},
blk(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.m9X(new A.lp9(p,u,r),new A.lpa(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lpa.prototype={
$1(d){var x=this,w=x.f
return new A.aV2(x.b,x.c,x.d,x.e,new A.lp_(x.a,w),null,w.l("aV2<0>"))},
$S(){return this.f.l("aV2<0>(c)")}}
A.lp_.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lp9.prototype={
$1(d){var x=null
return B.a([E.E6(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lp0(this.a,d),!1)],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lp0.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.ltJ.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.cW("maya"),t=B.d(v.a.c.cW("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wr(new A.aSW(u,x),x,!1,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.ltK.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=B.b6(F.cIn,x,x,this.b,x,x,x,x,x,x,x,x,x,x)
s=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.J(x,!0,x,E.wr(new A.Hn(q,x),A.ozz(t),!1,x,s,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:222}
A.ltM.prototype={
$1(d){var x=this.a
new A.lti(x,d).$0()
x.W()
return null},
$S:z+25}
A.lti.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.ltN.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.ltO.prototype={
$1(d){var x=this.a
new A.lth(x,d).$0()
x.W()
return null},
$S:8}
A.lth.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.ltP.prototype={
$1(d){return d.c},
$S:z+26}
A.ltQ.prototype={
$1(d){var x=this.a
new A.ltg(x,d).$0()
x.W()
return null},
$S:z+27}
A.ltg.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.ltR.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:295}
A.ltS.prototype={
$1(d){var x=this.a
new A.ltf(x,d).$0()
x.W()
return null},
$S:3}
A.ltf.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.ltT.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aW(C.i.a2(d*60))},
$S:z+28}
A.ltU.prototype={
$1(d){var x=this.a
new A.lte(x,d).$0()
x.W()
return null},
$S:8}
A.lte.prototype={
$0(){return this.a.e=C.i.a2(this.b*60)},
$S:0}
A.lvD.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,H.C(B.a([A.nr4(B.d(w?"Cmd":"Ctrl",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),A.nr4(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))],y.p),C.h,x,C.b,C.f,4,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:172}
A.ltV.prototype={
$1(d){var x=null
return E.wr(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"),x)},
$S:z+0}
A.ltX.prototype={
$1(d){var x=null
return E.wr(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"),x)},
$S:z+0}
A.ltY.prototype={
$1(d){var x=null
return E.wr(F.fnB,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.ltZ.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=H.C(B.a([H.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),H.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:49}
A.jFo.prototype={
$1(d){var x=this.a
x.n(new A.jFf(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jFf.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iMk.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qK(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=B.a([E.nr1($.dl(),p.v(0,"start"),m,u,o,l,q.gpB(),n),new B.a7(C.F,u,u,A.oFq(r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iM0(t)),u)],y.p)
x=p.v(0,"end")
if(x!=null)n.push(new A.dw3(x,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.x)
for(l=y.F,w=0;w<3;++w){v=I.bh[w]
m.push(new E.zj(v.a,D.aW(v.b,s),l))}n.push(E.eJb(m,o,new A.iM2(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
n.push(E.a2q(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iM3(t),u,u,u,u,u,u))
return B.h(n,C.k,u,C.b,C.f,16,C.c)},
$S:87}
A.iM0.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLx(x,d).$0()
w.W()
return null},
$S:2}
A.iLx.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iM2.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLw(x,d).$0()
w.W()
return null},
$S:1}
A.iLw.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iM3.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iLu(x,d).$0()
w.W()
return null},
$S:1}
A.iLu.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.m3o.prototype={
$1(d){if(d!=null)this.a.$1(d.a*60+d.b)},
$S:z+7}
A.lN0.prototype={
$0(){return new G.a5(new A.lM1(this.a),null)},
$S:z+6}
A.lM1.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gR()
x=(a3==null?C.w:a3).Z(1)
w=a5.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===I.ao?"\u060c ":" \xb7 "
a3=this.a
t=a3.a.c.gnN()
s=new D.e(a3.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
A.ekB(a3,1)
r=y.Y
q=B.a([],r)
if(t.length===0)q.push(new A.lLs(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lLt(a3,t[o]))
q.push(new A.lLu(a3,t))
n=new A.VK(s,q,Ah.ik)
m=a3.a.c.gnZ()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
A.ekB(a3,v?3:2)
q=B.a([],r)
if(m.length===0)q.push(new A.lLv(a3))
for(p=G.a_(m,0,y._),l=J.O(p.a),p=p.b,k=new G.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.Z())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lLw(j,a3))}q.push(new A.lLx(a3))
h=new A.VK(s,q,Z.nx)
g=a3.a.c.gmJ()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
A.ekB(a3,v?4:5)
q=B.a([],r)
if(g.length===0)q.push(new A.lLy(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lLz(g[o],a3))
f=new A.VK(s,q,Z.nz)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
A.ekB(a3,v?2:3)
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lLA(I.bT[o],a3))
e=new A.VK(s,r,Z.m8)
s=a3.a.c.jw(I.iQ)
d=O.lm(new A.lLC(a3,v,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.lMl()
a0=new G.co(A.oBS(a3),a3.w)
a1=new G.co(A.oCf(a3),a3.y)
r=a3.a.c.b.b
q=$.dl()
p=new D.e(r).gcr()[B.b5(q)-1]
l=r===I.ao?"\u060c ":" \xb7 "
q=new D.e(r).hH(q)
r=a3.c
r.toString
r=E.cO(r)
if(r==null)r=$.cN()
k=a3.c
k.toString
k=E.cO(k)
if(k==null)k=$.cN()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.a.u(k.a.d3),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.cO(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.cN():q).b.cx,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([U.lT(a2,B.a([new U.fu(a2,a2,B.a([a0,C.an,a1],p))],y.T),Y.nX,S.dC,S.fD),A.oBg(a3,n,e,t.length!==0),H.C(B.a([H.R(s.$1(B.a([h,f],p)),1),H.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.iy(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:9}
A.lLs.prototype={
$1(d){var x=null
return E.wr(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lLt.prototype={
$1(d){return A.oBu(this.a,this.b,d)},
$S:58}
A.lLu.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:new D.e(v).nY(new B.aU(t,new A.lK1(),B.aM(t).l("aU<1>")).gaf(0),t.length)
v=v==null?x:B.d(v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wr(F.fnA,new A.lK2(w),!1,v,u,x,x)},
$S:z+0}
A.lK1.prototype={
$1(d){return d.y},
$S:z+2}
A.lK2.prototype={
$0(){return this.a.bv(I.d7)},
$S:0}
A.lLv.prototype={
$1(d){var x=null
return E.wr(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lLw.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.wr(new A.Hn(new A.bm1(w,t),new G.aw("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nM(q)+A.ngP(s)+s.a.c.c4(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,t)},
$S:58}
A.lLx.prototype={
$1(d){var x=null,w=this.a
return E.wr(F.fnq,new A.lK0(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.lK0.prototype={
$0(){return this.a.bv(I.f9)},
$S:0}
A.lLy.prototype={
$1(d){var x=null
return E.wr(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lLz.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wr(new A.Hn(F.dDF,new G.aw("today-later-lead-"+w.a,y.O)),new A.lK_(v,w),!1,B.d(new D.e(u).gcr()[B.b5(w.f)-1]+A.ngP(v)+v.a.c.c4(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.lK_.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lLA.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.wr(new A.aSW(x,new G.aw("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v,v)},
$S:z+0}
A.lLC.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this.a,p=new D.e(q.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten")
A.ekB(q,this.b?5:4)
x=B.a([],y.Y)
if(J.fh(q.a.c.z.a[0]))x.push(new A.lJY(q))
for(w=G.a_(q.a.c.z.a[0],0,y.n),v=J.O(w.a),w=w.b,u=new G.a0(v,w),t=this.c;u.B();){s={}
r=u.c
r=r>=0?new B.v(w+r,v.gF()):B.M(B.Z())
s.a=s.b=null
s.b=r.a
s.a=r.b
x.push(new A.lJZ(s,q,t,e))}return new A.VK(p,x,As.pL)},
$S:z+29}
A.lJY.prototype={
$1(d){var x=null
return E.wr(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lJZ.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=K.FP
break
case 1:x=F.aAV
break
case 2:x=K.a9d
break
case 3:x=K.FQ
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
return E.wr(new A.Hn(x,new G.aw("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.jF(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t,t)},
$S:z+0}
A.lMl.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lE4.prototype={
$3$level(d,e,f){var x=f?S.fD:S.m5
return U.lT(null,B.a([new U.fu(null,null,B.a([d,C.an,e],y.p))],y.T),Y.nX,S.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:174}
A.lGb.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.lGn.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.cr4(null,new A.lGZ(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giU()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:10}
A.lGZ.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a,m=B.d(n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),l=p.b,k=B.a([E.Kd(B.d(new D.e(l.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,new A.lGN(d),!1)],y.p),j=p.c,i=C.i.G(j,1,1.6)
j=j>1.4?4:6
x=new D.e(l.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.K)
for(v=p.d,u=v.length,t=y.s,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=l.a.c
w.push(new E.Ke(D.aW(r.b,q.b.b),new A.lGO(d,r),o,B.a([q.c4(r.d)],t)))}return E.bvk(k,B.J(o,o,o,new B.t(new B.D(0,1/0,0,52*i*j),E.nqZ(!0,w,o,x,o),o),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o),m)},
$S:z+3}
A.lGN.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lGO.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lFx.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).oa(s)
u=new D.e(u.a.c.b.b).oJ(x)
t=w.e
t=w.d?t.cN:t.d3
return new B.hf(B.J(v,v,v,A8.cJ(C.F,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.cy.cC(t,V.a5),v,C.U,v,v,v),A9.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lGc.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:75}
A.lGd.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.E6(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dCD,!1,A0.hG,s.gop(),!1)
s=u.b.length===0
x=s?t:u.c
w=E.l9(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dC9,!1,A0.i_,x,!1)
if(u.d)v=A_.tq(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.E6(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dD0,!1,t,s,!1)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new H.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lIQ.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gR()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj6().length)
t=new D.e(o.a.c.b.b).aW(this.b)
v=o.a.c.b.b
s=new A.cgK(F.a9i,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lIG(o),A2.w3)
r=new A.cgK(K.FQ,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lIy(o),A2.w4)
q=new A.eoe(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new A5.e8(H.C(B.a([H.R(s,1),H.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(H.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lIG.prototype={
$0(){return this.a.bv(I.d7)},
$S:0}
A.lIy.prototype={
$0(){return this.a.bv(I.f9)},
$S:0}
A.lEs.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.jMc.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.lU0.prototype={
$2(d,e){return d>e?d:e},
$S:41}
A.iwu.prototype={
$2(d,e){var x,w,v=null,u=B.a([],y.p),t=this.a,s=t.c
if(s>0){x=e.d
w=this.b
u.push(new B.u(16,C.i.G(x*s,2,x-1),new B.aA(Ag.rK(E.brY(w,0),B.a([w.x2],y.a),3),!0,v,v),v))}s=this.b
u.push(new B.u(24,1,new B.aA(t.d?s.Q:s.as,!0,v,v),v))
return B.h(u,C.h,v,C.dp,C.j,0,C.c)},
$S:16}
A.lZN.prototype={
$1(d){return new E.a2r(d,null)},
$S:z+31}
A.lZv.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bvk(B.a([E.Kd(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lZa(d),!1),E.l9(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,!0,x,new A.lZb(d),!1),E.E6(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lZc(d),!1)],y.p),u,v)},
$S:z+3}
A.lZa.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZb.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZc.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m_t.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lY6.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.afD(E.a2p(B.a([E.E6(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lXP(h),!1)],y.p),k,k,K.ake,x),k,k,!0,k)}g=B.a([],y.L)
for(x=G.a_(B.a([new B.v(h.w,N.aG),new B.v(h.x,N.bp),new B.v(h.y,N.bp),new B.v(h.z,N.aG)],y.U),0,y.b),w=J.O(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a2s(s.a,new D.e(u).gkh()[t].a,new D.e(u).gkh()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.P)
for(r=0;r<4;++r){u=I.bJ[r].a
q=F.dMf[u]
p=new D.e(h.a.c.b.b)
v.push(new E.HS(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),[p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u]))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.cW(j)
n=h.a.c.cW(j)
m=B.d(h.a.c.cW(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.wr(new A.aSW(n,k),new A.lXQ(h),!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.oCI(h)
break
case 1:o=A.oyU(h)
break
case 2:o=A.ozT(h)
break
case 3:o=A.ozF(h)
break
default:o=k}return E.nrp(new E.aYx(v,q.a,new A.lXR(h),o,k,!1,F.fq8,u,p==null,k),x.gpE(),w,g)},
$S:138}
A.lXP.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fd(I.bj)
return null},
$S:0}
A.lXR.prototype={
$1(d){return this.a.bv(I.bJ[d])},
$S:2}
A.lXQ.prototype={
$0(){return this.a.bv(I.o4)},
$S:0}
A.kMB.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.kMC(w),t=new A.kMD(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nqU(q,new A.kMy(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kMz(u),new A.kMA(u),L.i8,s,"Stint")},
$S:z+32}
A.kMC.prototype={
$1(d){var x=this.a
return new A.cll(x.gfw(),x.e)},
$S:7}
A.kMD.prototype={
$1(d){var x=this.a,w=E.o3N(x.r,x.f,d)
if(x.c)return w.lD(Az.hY)
return w},
$S:z+33}
A.kMz.prototype={
$1(d){return B.a([A.njh(this.a)],y.f)},
$S:150}
A.kMA.prototype={
$1(d){return A.njh(this.a)},
$S:103}
A.kMy.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gR()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oE(!0,q)
r=this.a
x=B.az(y.q,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cG(C.cT,!u,!1,!1,u,C.aO),new A.kMw(r))}e.toString
return new O.ho(s,B.hy(Ay.Dn(new Ad.hw(x,e,t),new A.kMx(r)),q),t)},
$S:z+22}
A.kMx.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.kMw.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mbt.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:128};(function installTearOffs(){var x=a._instance_0u
x(A.c_3.prototype,"giv","cd",8)
var w
x(w=A.brb.prototype,"gi9","hl",4)
x(w,"gip","eb",8)
x(w,"gkT","i5",4)})();(function inheritance(){var x=a.inheritMany
x(B.k,[A.bZM,A.aV2,A.aTL,A.bQs,A.cll])
x(B.m,[A.c_3,A.c8g,A.c_w,A.brb,A.ed1])
x(B.dV,[A.iDN,A.iDO,A.iJl,A.iIZ,A.iGU,A.iGO,A.lkb,A.ljY,A.ljw,A.liH,A.lgP,A.lij,A.lbO,A.lbj,A.m2R,A.lwt,A.lqM,A.ltT,A.ltZ,A.iMk,A.lM1,A.lLC,A.lGc,A.lGd,A.lIQ,A.lU0,A.iwu,A.lY6,A.kMB,A.kMy])
x(B.d6,[A.iEl,A.iEn,A.iJb,A.iGJ,A.iGK,A.iEU,A.iEV,A.iGL,A.iGM,A.iGN,A.iGP,A.iGQ,A.iGR,A.keW,A.lkU,A.lkT,A.lkq,A.ljA,A.ljz,A.ljx,A.ljy,A.lfv,A.lgU,A.lid,A.lgD,A.lgC,A.lgB,A.lgA,A.l7u,A.l7v,A.l8U,A.leJ,A.lcb,A.laK,A.laL,A.laM,A.laN,A.lc9,A.lbk,A.maR,A.maS,A.mal,A.lq_,A.lpZ,A.lrB,A.lrA,A.lwk,A.lpF,A.lpa,A.lp_,A.lp9,A.ltJ,A.ltK,A.ltM,A.ltN,A.ltO,A.ltP,A.ltQ,A.ltR,A.ltS,A.ltU,A.lvD,A.ltV,A.ltX,A.ltY,A.jFo,A.iM0,A.iM2,A.iM3,A.m3o,A.lLs,A.lLt,A.lLu,A.lK1,A.lLv,A.lLw,A.lLx,A.lLy,A.lLz,A.lLA,A.lJY,A.lJZ,A.lMl,A.lE4,A.lGb,A.lGZ,A.lFx,A.jMc,A.lZN,A.lZv,A.lXR,A.kMC,A.kMD,A.kMz,A.kMA,A.mbt])
x(B.dR,[A.le1,A.lie,A.lif,A.lig,A.lih,A.lii,A.l8y,A.l8z,A.l84,A.l8A,A.l7w,A.l70,A.l7x,A.l7y,A.lfg,A.lf4,A.lew,A.leL,A.ldI,A.la0,A.l9Z,A.l9Y,A.l9X,A.lbQ,A.lbR,A.mam,A.lwO,A.lqK,A.lqN,A.lrW,A.lra,A.lse,A.lw0,A.lw2,A.lpo,A.lp0,A.lti,A.lth,A.ltg,A.ltf,A.lte,A.jFf,A.iLx,A.iLw,A.iLu,A.lN0,A.lK2,A.lK0,A.lK_,A.lGn,A.lGN,A.lGO,A.lIG,A.lIy,A.lEs,A.lZa,A.lZb,A.lZc,A.m_t,A.lXP,A.lXQ,A.kMx,A.kMw])
x(B.i,[A.Hn,A.bm1,A.dGD,A.bWk,A.cgK,A.VK,A.eoe,A.dr_,A.edk,A.aSW,A.dw3])})()
B.cy(b.typeUniverse,JSON.parse('{"bZM":{"k":[],"b":[]},"aV2":{"k":[],"b":[]},"aTL":{"k":[],"b":[]},"c_w":{"m":["aTL"]},"VK":{"i":[],"b":[]},"brb":{"m":["cll"]},"bQs":{"k":[],"b":[]},"cll":{"k":[],"b":[]},"c_3":{"m":["bZM"]},"c8g":{"m":["aV2<1>"]},"Hn":{"i":[],"b":[]},"bm1":{"i":[],"b":[]},"dGD":{"i":[],"b":[]},"bWk":{"i":[],"b":[]},"cgK":{"i":[],"b":[]},"eoe":{"i":[],"b":[]},"dr_":{"i":[],"b":[]},"edk":{"i":[],"b":[]},"aSW":{"i":[],"b":[]},"dw3":{"i":[],"b":[]},"ed1":{"m":["bQs"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eS"),C:x("uf<en>"),B:x("uf<uB>"),D:x("uf<xb>"),F:x("zj<l>"),d:x("zj<ek>"),j:x("zj<el>"),k:x("aX"),I:x("e2"),K:x("o<Ke>"),P:x("o<HS>"),Z:x("o<zi>"),u:x("o<uf<en>>"),V:x("o<uf<uB>>"),A:x("o<uf<xb>>"),x:x("o<zj<l>>"),E:x("o<zj<ek>>"),G:x("o<zj<el>>"),z:x("o<R0>"),o:x("o<Nc>"),L:x("o<a2s>"),a:x("o<f>"),R:x("o<fM>"),e:x("o<cF>"),c:x("o<dd>"),U:x("o<+(dM<m<k>>,jv)>"),f:x("o<d4<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),Y:x("o<b(A)>"),r:x("al<fk>"),J:x("al<m<k>>"),g:x("al<c_w>"),t:x("al<brb>"),w:x("eT"),W:x("en"),b:x("+(dM<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),q:x("h_"),aa:x("ef"),N:x("l"),cL:x("ek"),b3:x("el"),m:x("uB"),aG:x("xb"),v:x("lE<l>"),O:x("aw<l>"),l:x("b"),h:x("b(A)"),y:x("A"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
F.bk7=new E.afG(null,56,null)
F.cI5=new B.j(57367,"CarbonIcons","carbon_ui",!1)
F.cIb=new B.j(57397,"CarbonIcons","carbon_ui",!1)
F.cIc=new B.j(57400,"CarbonIcons","carbon_ui",!1)
F.cIk=new B.j(57409,"CarbonIcons","carbon_ui",!1)
F.a9i=new B.j(57414,"CarbonIcons","carbon_ui",!1)
F.cIn=new B.j(57418,"CarbonIcons","carbon_ui",!1)
F.aAV=new B.j(57430,"CarbonIcons","carbon_ui",!1)
F.aAW=new B.j(57433,"CarbonIcons","carbon_ui",!1)
F.cIq=new B.j(57434,"CarbonIcons","carbon_ui",!1)
F.cIt=new B.j(57448,"CarbonIcons","carbon_ui",!1)
F.cIu=new B.j(57450,"CarbonIcons","carbon_ui",!1)
F.cI_=new B.j(57352,"CarbonIcons","carbon_ui",!1)
F.dC9=new B.c4(F.cI_,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dCf=new B.c4(K.a9d,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dCq=new B.c4(K.a9j,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dCz=new B.c4(K.FP,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cI4=new B.j(57366,"CarbonIcons","carbon_ui",!1)
F.dCD=new B.c4(F.cI4,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.aCn=new B.c4(K.FQ,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dD0=new B.c4(F.aAV,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dD1=new B.c4(F.aAW,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cIa=new B.j(57393,"CarbonIcons","carbon_ui",!1)
F.dDd=new B.c4(F.cIa,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cIr=new B.j(57437,"CarbonIcons","carbon_ui",!1)
F.dDr=new B.c4(F.cIr,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dDF=new B.c4(K.aAR,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cIl=new B.j(57411,"CarbonIcons","carbon_ui",!1)
F.cIs=new B.j(57438,"CarbonIcons","carbon_ui",!1)
F.dMf=x([F.cIl,F.a9i,K.FQ,F.cIs],B.L("o<j>"))
F.fnk=new A.dGD(Af.kQ)
F.fnq=new A.Hn(F.aCn,null)
F.dDe=new B.c4(F.a9i,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fnA=new A.Hn(F.dDe,Ai.oS)
F.cIi=new B.j(57406,"CarbonIcons","carbon_ui",!1)
F.dCJ=new B.c4(F.cIi,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fnB=new A.Hn(F.dCJ,null)
F.fq8=new A.edk(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pgf","oaK",()=>{var w,v,u=B.a([],B.L("o<dX>"))
for(w=$.noO(),v=0;v<6;++v)u.push(w[v].d)
return u})
x($,"pdk","o9c",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.oaK(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["SRqBFlsq5654FkybljQPQheybqI="]=a.current})($__dart_deferred_initializers__);