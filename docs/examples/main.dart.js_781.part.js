((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,V,G,T,A3,D,O,A4,L,A5,P,W,A6,I,A7,A8,A9,Q,Aa,Ab,A_,X,Ac,Ad,A0,Ae,Af,R,Ag,U,S,Ah,Ai,Aj,Ak,A1,Al,N,H,Am,M,An,Ao,Ap,Aq,A={
nle(d){var x,w,v,u,t=null,s=Q.wD(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=B.d(new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
s=B.d(new D.e(s).aZ(r),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aZ(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.e4
break A}u=N.eY
break A}s=A.mGR(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),x,t,u,s)
x=d.a.c.b.b
v=B.d(new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).aZ(p),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return B.a([s,A.mGR(t,t,v,B.d(new D.e(d.a.c.b.b).q4(o),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x)],y.z)},
o2G(d){var x,w,v,u=null,t=d.a.c.glu().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=B.d(new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(w).pz(x.gpN(),t),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=A.mGR(u,u,v,B.d(new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,x)
break A}return x},
nkU(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wB(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).gkY()
s=Q.wC(s)
return B.h(B.a([E.W5(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.adX(new E.br6(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nkB(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glu().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.cK(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cJ():m).b.r,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.cK(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cJ():m).b.r,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wz(n)
x=d.a.c
C.d.D(p,B.a([o,new E.brh(n,m,new A.jWc(d),new D.e(x.b.b).gkY(),Q.wA(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.W5(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.adX(p,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
o5R(d){var x=null
return An.w3(B.J(x,x,x,B.u0(C.n,x,d.f,C.e0,B.uY(),new A.kZ_(d),x,x,C.jb,!1,x,C.jr),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kZ0(d),y.H)},
o5t(d){return new A.kSE(d)},
nmK(d){var x
d.e.fN(M.dt)
x=d.a.c
new A.kU0().$1(x.c)
x.W()},
o5E(d){var x,w,v,u,t,s,r,q,p,o=null,n="Search tasks",m="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",l="Aufgaben durchsuchen",k=d.a.c,j=k.c,i=k.gjx(),h=J.hf(d.a.c.z.a[3])&&j.gno()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.aV4(B.a([E.W6(E.wU(B.b2(F.az8,o,o,o,o,o,o,o,o,o,o,o,o,o),k.ge_(),o,x,o),x),d.giM()],v),o,w)
t=new A.kVe()
w=d.a.c.b.b
x=new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l)
x=B.J(o,o,o,E.n_L(d.e,new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l),new A.kWv(d)),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,x,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o)
w=A.o5e(d)
k=j.gj6()
s=d.a
if(k===0)k=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{k=s.c.b.b
k=new D.e(k).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(k).dI(j.gj6())+")"}w=E.kF(B.d(k,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,F.dxf,!1,o,w,!1)
k=d.a.c
s=k.e
r=B.b2(s?K.SF:F.cC7,o,o,o,o,o,o,o,o,o,o,o,o,o)
k=k.b.b
k=B.a([x,A_.tH(w,o,o,8,E.kF(B.d(s?new D.e(k).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(k).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,r,!1,o,new A.kWw(d),!1),8)],v)
if(j.gj6()>0){x=B.a([],v)
w=j.a
if(w!==L.fo)x.push(t.$2(new D.e(d.a.c.b.b).tU(w),new A.kWx(d)))
for(w=j.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.ca(s),new A.kWy(d,s)))}for(w=j.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.d0(s),new A.kWz(d,s)))}k.push(A1.i4(x,M.au,8,8))}if(d.a.c.e)k.push(A.o4s(d))
x=d.a
if(h){w=B.b2(K.SG,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=A.o5t(d)
p=E.a1a(B.a([E.kF(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,!1,o,q,!1)],v),w,r,K.AQ,s)}else{w=B.b2(K.a8c,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=E.a1a(C.aE,w,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),K.AQ,s)}x=d.a.c
if(x.y!==L.es){k=B.aL(k,y.l)
k.push(d.kc(new A.kWB(p)))
return E.mGP(A.ae_(B.h(k,C.k,o,C.b,C.j,16,C.c),o,o,!0,u),x.ge_())}k=B.aL(k,y.l)
w=i.length
if(w===0)k.push(p)
else k.push(E.W5(B.d(new D.e(d.a.c.b.b).oz(w),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))
return E.mGP(A.ae_(Aq.tn(0,o,C.n,o,C.u,o,M.h6,o,o,o,!1,o,C.x,!1,B.a([new At.oa(B.h(k,C.k,o,C.b,C.j,16,C.c),o),Au.L2(new A.kWC(i,d),i.length,o),Av.a_k],v)),o,o,!1,u),x.ge_())},
o4s(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=y.N,k=A.nmj(d,T.fJ(d.a.c.d,l)),j=d.a.c
j=B.J(m,m,m,E.ez7(m,B.d(new D.e(j.b.b).oC(T.fJ(j.d,l).a.a),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),K.E1,m),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
x=d.a.c
w=y.p
x=H.bf(M.K,B.a([j,E.Jq(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,m,x.goB(),!1)],w),M.az,C.y,M.K,8,8,m)
j=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=k.length,t=y.v,s=0;s<k.length;k.length===u||(0,B.H)(k),++s){r=k[s]
q=r.a
p=r.c
p.toString
o=d.a.c
n=B.ml(l)
n.D(0,o.d)
v.push(new E.ae8(q,new E.a16(p,q,new T.lO(n,t).gag(0)===0?m:r.b,m,m,m),m))}return B.h(B.a([x,E.n_U(v,j)],w),C.k,m,C.b,C.j,8,C.c)},
o4E(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=T.fJ(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.GH(new A.bRi(x,q),q):new A.aPR(o.d0(e.e),q)
m=d.a.c
w=B.d(D.aX(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.ca(e.d)
v=d.a.c.b.b
u=v===I.ao?"\u060c ":" \xb7 "
t=E.vI(new B.a4(!0,o,q),new A.kNC(d,e),x,B.d(m+u+new D.e(v).hK(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q)
o=d.a.c
if(o.e)t=new B.cW(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.n_O(t,B.a([new E.Mf(m,new A.kND(d,n,e),!1),new E.Mf(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.kNE(d,n),!0)],y.o))
if(d.a.c.e)r=s
else{if(x){o=d.c
o.toString
o=E.cK(o)
if(o==null)o=$.cJ()
m=d.c
m.toString
m=E.n_F(o.a,E.pS(m)+1)
o=m}else o=C.E
r=new B.az(o,!0,H.B(B.a([H.R(s,1),new B.n(Ak.mC,A.o4P(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q),q)}if(!f)return r
p=d.c
p.toString
p=E.cK(p)
return new B.ac(new B.ah(q,q,new B.c3(C.p,C.p,new B.as((p==null?$.cJ():p).a.ch,1,C.L,-1),C.p),q,q,q,q,C.V),C.cE,r,q)},
nmj(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.nl(d.a.c.z.a[3],new A.kMD(e)).cJ(0,new A.kME()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b2(s?F.cCs:K.Fm,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.yM(x,new A.kMF(d,e,s),u,!1),new E.yM(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.kMG(d,e),B.b2(F.cCd,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.yM(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.kMH(d,e),B.b2(K.aza,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.Z)},
o4P(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===I.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.mGM(new A.kNY(t+s+f),A.nmj(d,e),u)},
blt(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$blt=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cK(),$async$blt)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$blt,w)},
nmz(d,e){return A.blt(d,e,new A.kTN(d,e))},
e8q(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e8q=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lMj(null,new A.kTi(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e8q)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.blt(d,e,new A.kTj(d,e,u)),$async$e8q)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e8q,w)},
kOy(d){return A.o4Z(d)},
o4Z(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kOy=B.ar(function(e,f){if(e===1)return B.an(f,w)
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
return B.ae(A.lMj(new A.kQP(u,d),new A.kQQ(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kOy)
case 2:return B.ao(null,w)}})
return B.ap($async$kOy,w)},
o5e(d){return new A.kSm(d)},
obB(d){return new G.a6(new A.lFl(d),null)},
lMj(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aC(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.lN8(x,i))
return E.nBO(e,g,v==null?C.aE:v,w,i)}return E.cl4(u,new A.lN9(d,h,e,f,i),g,i)},
l3c(d,e,f){var x,w,v,u,t=null,s=E.W5(B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.X())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.exi(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
o6N(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.A)
for(x=y.D,w=0;w<2;++w){v=Aa.eJ[w]
u=new D.e(d.a.c.b.b)
n.push(new E.tS(v,[u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],x))}t=E.mGU(q.gUh(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.aV4(B.a([d.giM()],y.p),s,q)
return A.ae_(d.kc(new A.l9j(t,d,p)),s,1136,!0,q)},
nnb(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qv(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.W6(E.wU(B.b2(K.a8d,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.l3G(d),v,x,v),x)
w=H.R(B.J(v,v,v,new B.a4(!0,new G.a6(new A.l3I(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return H.B(B.a([x,w,E.W6(E.wU(B.b2(K.a8e,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.l3J(d),v,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
o6d(a8,a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=a8.c
a7.toString
a7=E.cK(a7)
if(a7==null)a7=$.cJ()
x=a8.c
x.toString
x=E.cK(x)
w=(x==null?$.cJ():x).a
x=a8.a.c
v=x.Q
u=x.mA(v)
x=a8.c
x.toString
x=B.S(x,C.z)
x=x==null?a6:x.gT()
t=(x==null?C.w:x).a1(1)>=1.6
if(u.length===0)return E.a1a(C.aE,F.aAA,a6,K.AQ,B.d(new D.e(a8.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))
x=a8.a.c.pJ(v,a9)
s=y.p
r=B.a([],s)
for(q=a8.a.c.nt(v),p=q.length,a7=a7.b.x,o=w.cM,n=y.R,m=w.cY,l=0;l<q.length;q.length===p||(0,B.H)(q),++l){k=q[l]
j=new D.e(a8.a.c.b.b).nK(k)
if(t)i="\n"
else i=a8.a.c.b.b===I.ao?"\u060c ":" \xb7 "
h=a8.a.c
h=new D.e(h.b.b).aZ(h.hC(v)[B.b7(k)-1])
i=B.a([new B.bQ(i+h,a6,a6,C.a2,a6,a6,a6,a6,a6,a6,new B.aD(!0,m,a6,a6,a6,a6,a6,C.aH,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))],n)
h=B.a([],s)
for(g=C.d.gaO(u),f=new B.m3(g,new A.l2Z(k));f.B();){e=g.gF().a
d=e[4]
a0=a8.a.c.b.b
a1=D.aX(e[3],a0)
a0=new D.e(a0).fV(e[5])
a2=new D.e(a8.a.c.b.b).fV(e[1])
a3=a8.a.c
a4=a3.b.b===I.ao?"\u060c ":" \xb7 "
a3=a3.ca(e[4])
a5=t?"\n"+new D.e(a8.a.c.b.b).aZ(e[1]-e[5]):""
e=t?a6:new B.N(new D.e(a8.a.c.b.b).aZ(e[1]-e[5]),a6,a7.cF(o,V.a4),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6)
h.push(new E.Me(new B.N(a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new B.N(a0+"\u2013"+a2+a4+a3+a5,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new A.GH(new A.bhX(d,a6),a6),e,a6,a6,!1,a6))}r.push(new E.a14(new B.N(a6,new B.bQ(j,i,a6,C.a2,a6,a6,a6,a6,a6,a6,a6),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),B.h(h,C.k,a6,C.b,C.j,0,C.c),!1,a6,k,a6))}return E.n_o(r,x,K.eJ_,!0,new A.l3_(a8,v))},
o73(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kt(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.am(a0),B.au(a0),B.aF(a0)+x,0,0,0,0)
w=d.a.c.hC(a0)
v=y.s
u=B.a([],v)
for(f=G.a_(e,0,f),t=J.P(f.a),f=f.b,s=new G.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.X())
q=d.a.c.b.b
u.push(new D.e(q).gct()[B.b7(r.b)-1]+" "+new D.e(q).aZ(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gT()
f=(f==null?C.w:f).a1(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aE(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===I.ao?I.ci[B.b7(o)-1]:new D.e(u).gct()[B.b7(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.P(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.X())
r.push(new R.cO(l.a,l.b/60))}u=B.a([new R.di(u,r)],y.c)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a4(!0,E.n_q(v,180*C.i.H(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
l3U(d){var x=0,w=B.aq(y.H),v,u,t
var $async$l3U=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.g)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lMj(new A.l4s(u,d),new A.l4t(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$l3U)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.mzh(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ao(null,w)}})
return B.ap($async$l3U,w)},
nnc(d){return new A.l4M(d)},
o6v(d){return new A.l53(d)},
l8p(d){var x=0,w=B.aq(y.H),v
var $async$l8p=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.cl4(null,new A.l8T(d),v,y.y),$async$l8p)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fg(I.bk)}return B.ao(null,w)}})
return B.ap($async$l8p,w)},
l2_(d,e,f,g,h,i,j){return new A.l2H(e,f,i,d,h,g,j)},
o6A(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.cK(i)
if(i==null)i=$.cJ()
x=y.Y
w=A.l3c(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.l6m(d),new A.l6n(d,i.a.eG)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.l2_(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gEO(),new A.l6o(j),L.iB,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.l3c(d,v,B.a([u,A.l2_(d,t,new A.l6p(d),new A.l6q(j),Aw.zB,s,y.i),A.l2_(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.l6r(),new A.l6s(j),I.i9,j.b,y.aa),A.l2_(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.l6t(d),new A.l6u(j),Ax.Gn,j.c,y.y)],x))
i=d.a.c.b.b
s=E.W5(B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,E.n_K(new A.l6v(d),5,60,5,new A.l6x(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),t/60)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.l8f(P.eC())
p=A.l3c(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.l6y(d,t),new A.l6z(d,t)],x))
o=A.l3c(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.l6A(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.ae_(new G.a6(new A.l6B(w,q,o,r,p,d),n),n,1136,!0,E.aV4(B.a([d.giM()],u),n,x))},
oc8(d,e,f){return E.mGX(d,new A.lFT(f),new R.eD(C.q.cs(e,60),C.q.a6(e,60),0))},
mQC(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gT()
if((x==null?C.w:x).a1(1)>=1.5)x="\n"
else x=d.a.c.b.b===I.ao?"\u060c ":" \xb7 "
return x},
eaf(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
o9v(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.aV4(B.a([E.W6(E.wU(B.b2(F.cCe,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gis(),x,w,x),w),new G.co(d.giM(),d.z)],y.p),x,v)
return A.ae_(d.kc(new A.lp6(d)),x,1136,!0,v)},
o89(d,e,f,g){var x=null,w=new A.lgt()
return B.h(B.a([w.$2(E.W5(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.W5(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))),w.$3$level(B.jp(e.x6(),d.x,x,x),f.x6(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
o8J(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jq("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj9()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.liu(j),v),v.l("b4.E"))
w=d.c
w.toString
w=E.cK(w)
t=(w==null?$.cJ():w).a
w=d.c
w.toString
w=E.cK(w)
s=(w==null?$.cJ():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gT()
q=(w==null?C.w:w).a1(1)
w=new A.lhT(d,j,s,x,t)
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
p=E.ez7(Ad.mo,p,K.Ot,x?K.aiW:K.aiX)
o=o.b
if(x){v.toString
v=o.b
v=D.aX(i.b,v)}else{v.toString
v=new D.e(o.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")}o=x?t.cM:t.cY
m=y.p
o=B.a([new B.a7(C.F,l,l,p,l),B.d(v,L.jt,l,l,l,l,l,l,l,l,s.ch.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.ca(i.d)+A.mQC(d)+new D.e(d.a.c.b.b).oD(j.a),l,l,l,l,l,l,l,l,l,s.r.u(t.cY),l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===I.lk&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).lf(r,v.d0(r.a[3])),l,l,l,l,l,l,l,l,l,s.r.u(t.cY),l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.r.u(t.cY),l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jF(C.eD)
k=O.lr(new A.liv(w),d.a.c.a.e.$0(),k,y.k)}return new G.a6(new A.liw(d,u,new A.liN(x,d,q,u),x,E.adX(B.h(B.a([v,k],m),C.k,l,C.cQ,C.j,8,C.c),Ac.lj,l,l,l)),L.iR)},
o9b(d){var x=$.du(),w=B.U(B.am(x),B.au(x),B.aF(x)+(1-B.b7(x)),0,0,0,0)
return new G.a6(new A.lkY(d,d.a.c.jd(w),d.a.c.hC(w)),null)},
o8m(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.ca(e.d)
q=d.a.c.b.b
v=y.O
u=e.y
t=B.d(D.aX(e.b,q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
q=p===x?B.J(r,r,r,F.fdt,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(q).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cW(B.J(r,r,u,E.vI(new B.a4(!0,new A.GH(new A.bRi(u,r),new G.aw("today-plan-lead-"+x,v)),r),new A.lgO(d,e),!1,s,t,q,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.aw("plan-"+x,v))},
mxa(d){var x=0,w=B.aq(y.l),v
var $async$mxa=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nwe(),$async$mxa)
case 3:v=new A.bM2(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$mxa,w)},
mSZ(d){return A3.Ae(new A.lNL(d),C.ac,null,C.ac,y.H)},
bUI:function bUI(d,e,f){this.c=d
this.d=e
this.a=f},
bUZ:function bUZ(){var _=this
_.e=_.d=$
_.c=_.a=null},
imM:function imM(d){this.a=d},
imN:function imN(d){this.a=d},
ini:function ini(d){this.a=d},
inj:function inj(d){this.a=d},
is0:function is0(d){this.a=d},
irF:function irF(d,e){this.a=d
this.b=e},
irS:function irS(){},
ipy:function ipy(d){this.a=d},
ipo:function ipo(d,e){this.a=d
this.b=e},
ipp:function ipp(d,e){this.a=d
this.b=e},
ipu:function ipu(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
inO:function inO(d,e){this.a=d
this.b=e},
inP:function inP(d,e){this.a=d
this.b=e},
ipr:function ipr(d,e){this.a=d
this.b=e},
ips:function ips(d,e){this.a=d
this.b=e},
ipt:function ipt(d,e){this.a=d
this.b=e},
ipv:function ipv(d,e){this.a=d
this.b=e},
ipw:function ipw(d,e){this.a=d
this.b=e},
ipx:function ipx(d){this.a=d},
jWc:function jWc(d){this.a=d},
kZ0:function kZ0(d){this.a=d},
kZ_:function kZ_(d){this.a=d},
kYz:function kYz(d){this.a=d},
kYl:function kYl(d){this.a=d},
kY7:function kY7(d){this.a=d},
kXM:function kXM(d){this.a=d},
kXL:function kXL(d,e){this.a=d
this.b=e},
kXJ:function kXJ(){},
kXH:function kXH(d,e){this.a=d
this.b=e},
kWX:function kWX(d,e){this.a=d
this.b=e},
kXK:function kXK(d){this.a=d},
kSE:function kSE(d){this.a=d},
kU0:function kU0(){},
kVe:function kVe(){},
kVj:function kVj(d){this.a=d},
kWv:function kWv(d){this.a=d},
kV1:function kV1(d){this.a=d},
kWw:function kWw(d){this.a=d},
kWx:function kWx(d){this.a=d},
kV0:function kV0(){},
kWy:function kWy(d,e){this.a=d
this.b=e},
kV_:function kV_(d){this.a=d},
kWz:function kWz(d,e){this.a=d
this.b=e},
kUZ:function kUZ(d){this.a=d},
kWB:function kWB(d){this.a=d},
kWC:function kWC(d,e){this.a=d
this.b=e},
kNC:function kNC(d,e){this.a=d
this.b=e},
kND:function kND(d,e,f){this.a=d
this.b=e
this.c=f},
kNc:function kNc(d,e,f){this.a=d
this.b=e
this.c=f},
kNE:function kNE(d,e){this.a=d
this.b=e},
kMD:function kMD(d){this.a=d},
kME:function kME(){},
kMF:function kMF(d,e,f){this.a=d
this.b=e
this.c=f},
kM9:function kM9(d,e,f){this.a=d
this.b=e
this.c=f},
kMG:function kMG(d,e){this.a=d
this.b=e},
kMH:function kMH(d,e){this.a=d
this.b=e},
kNY:function kNY(d){this.a=d},
kTN:function kTN(d,e){this.a=d
this.b=e},
kTC:function kTC(d,e){this.a=d
this.b=e},
kTi:function kTi(d){this.a=d},
kT7:function kT7(d,e){this.a=d
this.b=e},
kTj:function kTj(d,e,f){this.a=d
this.b=e
this.c=f},
kSm:function kSm(d){this.a=d},
kQQ:function kQQ(d,e){this.a=d
this.b=e},
kQv:function kQv(d,e){this.a=d
this.b=e},
kQ2:function kQ2(d,e,f){this.a=d
this.b=e
this.c=f},
kPA:function kPA(d,e){this.a=d
this.b=e},
kOY:function kOY(d,e){this.a=d
this.b=e},
kPB:function kPB(d,e){this.a=d
this.b=e},
kOW:function kOW(d,e){this.a=d
this.b=e},
kPC:function kPC(d,e){this.a=d
this.b=e},
kOV:function kOV(d,e){this.a=d
this.b=e},
kPE:function kPE(d,e){this.a=d
this.b=e},
kOU:function kOU(d,e){this.a=d
this.b=e},
kQP:function kQP(d,e){this.a=d
this.b=e},
kQw:function kQw(d,e){this.a=d
this.b=e},
kQx:function kQx(d,e,f){this.a=d
this.b=e
this.c=f},
kQ3:function kQ3(d){this.a=d},
lFl:function lFl(d){this.a=d},
lN8:function lN8(d,e){this.a=d
this.b=e},
lN9:function lN9(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lMF:function lMF(d,e){this.a=d
this.b=e},
lMG:function lMG(d){this.a=d},
l9j:function l9j(d,e,f){this.a=d
this.b=e
this.c=f},
l9_:function l9_(d,e,f){this.a=d
this.b=e
this.c=f},
l3G:function l3G(d){this.a=d},
l3I:function l3I(d,e){this.a=d
this.b=e},
l3J:function l3J(d){this.a=d},
l3_:function l3_(d,e){this.a=d
this.b=e},
l2Z:function l2Z(d){this.a=d},
l4M:function l4M(d){this.a=d},
l4t:function l4t(d,e){this.a=d
this.b=e},
l4s:function l4s(d,e){this.a=d
this.b=e},
l4c:function l4c(d,e){this.a=d
this.b=e},
l53:function l53(d){this.a=d},
l8T:function l8T(d){this.a=d},
l8A:function l8A(d){this.a=d},
l8B:function l8B(d){this.a=d},
l2H:function l2H(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
l2r:function l2r(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
l2f:function l2f(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
l26:function l26(d,e){this.a=d
this.b=e},
l2e:function l2e(d,e,f){this.a=d
this.b=e
this.c=f},
l27:function l27(d,e){this.a=d
this.b=e},
l6m:function l6m(d){this.a=d},
l6n:function l6n(d,e){this.a=d
this.b=e},
l6o:function l6o(d){this.a=d},
l63:function l63(d,e){this.a=d
this.b=e},
l6p:function l6p(d){this.a=d},
l6q:function l6q(d){this.a=d},
l62:function l62(d,e){this.a=d
this.b=e},
l6r:function l6r(){},
l6s:function l6s(d){this.a=d},
l61:function l61(d,e){this.a=d
this.b=e},
l6t:function l6t(d){this.a=d},
l6u:function l6u(d){this.a=d},
l6_:function l6_(d,e){this.a=d
this.b=e},
l6v:function l6v(d){this.a=d},
l6x:function l6x(d){this.a=d},
l5Z:function l5Z(d,e){this.a=d
this.b=e},
l8f:function l8f(d){this.a=d},
l6y:function l6y(d,e){this.a=d
this.b=e},
l6z:function l6z(d,e){this.a=d
this.b=e},
l6A:function l6A(d){this.a=d},
l6B:function l6B(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aRV:function aRV(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c2N:function c2N(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jmq:function jmq(d){this.a=d},
jmi:function jmi(d,e){this.a=d
this.b=e},
aQF:function aQF(d,e){this.c=d
this.a=e},
bVq:function bVq(){this.d=$
this.c=this.a=null},
iuR:function iuR(d){this.a=d},
iuy:function iuy(d){this.a=d},
iu6:function iu6(d,e){this.a=d
this.b=e},
iuz:function iuz(d){this.a=d},
iu5:function iu5(d,e){this.a=d
this.b=e},
iuA:function iuA(d){this.a=d},
iu4:function iu4(d,e){this.a=d
this.b=e},
lFT:function lFT(d){this.a=d},
lp6:function lp6(d){this.a=d},
lo8:function lo8(d){this.a=d},
lnA:function lnA(d){this.a=d},
lnB:function lnB(d,e){this.a=d
this.b=e},
lnC:function lnC(d,e){this.a=d
this.b=e},
lm9:function lm9(){},
lma:function lma(d){this.a=d},
lnD:function lnD(d){this.a=d},
lnE:function lnE(d,e){this.a=d
this.b=e},
lnF:function lnF(d){this.a=d},
lm8:function lm8(d){this.a=d},
lnG:function lnG(d){this.a=d},
lnH:function lnH(d,e){this.a=d
this.b=e},
lm7:function lm7(d,e){this.a=d
this.b=e},
lnI:function lnI(d,e){this.a=d
this.b=e},
lnK:function lnK(d,e,f){this.a=d
this.b=e
this.c=f},
lm5:function lm5(d){this.a=d},
lm6:function lm6(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
los:function los(){},
lgt:function lgt(){},
liu:function liu(d){this.a=d},
liN:function liN(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ljn:function ljn(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lj4:function lj4(d){this.a=d},
lj5:function lj5(d,e){this.a=d
this.b=e},
lhT:function lhT(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
liv:function liv(d){this.a=d},
liw:function liw(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lkY:function lkY(d,e,f){this.a=d
this.b=e
this.c=f},
lkR:function lkR(d){this.a=d},
lkJ:function lkJ(d){this.a=d},
lgO:function lgO(d,e){this.a=d
this.b=e},
GH:function GH(d,e){this.c=d
this.a=e},
bhX:function bhX(d,e){this.c=d
this.a=e},
jt_:function jt_(d){this.a=d},
dyc:function dyc(d){this.a=d},
bRi:function bRi(d,e){this.c=d
this.a=e},
cb1:function cb1(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
UG:function UG(d,e,f){this.c=d
this.e=e
this.a=f},
edO:function edO(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lvN:function lvN(){},
djh:function djh(d,e,f){this.c=d
this.d=e
this.a=f},
ifT:function ifT(d,e){this.a=d
this.b=e},
bmX:function bmX(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lBm:function lBm(){},
lB5:function lB5(d){this.a=d},
lAM:function lAM(d){this.a=d},
lAN:function lAN(d){this.a=d},
lAO:function lAO(d){this.a=d},
lC1:function lC1(d,e){this.a=d
this.b=e},
lzL:function lzL(d){this.a=d},
lzu:function lzu(d){this.a=d},
lzw:function lzw(d){this.a=d},
lzv:function lzv(d){this.a=d},
e3g:function e3g(d){this.a=d},
aPR:function aPR(d,e){this.d=d
this.a=e},
do6:function do6(d,e){this.c=d
this.a=e},
bM2:function bM2(d,e){this.c=d
this.a=e},
e2Y:function e2Y(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
krk:function krk(d){this.a=d},
krl:function krl(d){this.a=d},
krm:function krm(d){this.a=d},
kri:function kri(d){this.a=d},
krj:function krj(d){this.a=d},
krh:function krh(d,e){this.a=d
this.b=e},
krg:function krg(d){this.a=d},
krf:function krf(d){this.a=d},
lNL:function lNL(d){this.a=d},
cfr:function cfr(d,e){this.c=d
this.a=e},
n_A(d){return new E.br8(d,null)},
mGR(d,e,f,g,h,i){return new E.PY(i,f,g,d,h,!0,e,null,null,null)},
ae_(d,e,f,g,h){return new E.PX(d,h,e,g,f,null)}},F,E,K,Ar,Y,A2,Z,As,At,Au,Av,Aw,Ax,Ay,Az
J=c[1]
B=c[0]
C=c[2]
V=c[362]
G=c[352]
T=c[351]
A3=c[345]
D=c[240]
O=c[230]
A4=c[176]
L=c[948]
A5=c[321]
P=c[186]
W=c[273]
A6=c[212]
I=c[945]
A7=c[552]
A8=c[343]
A9=c[447]
Q=c[211]
Aa=c[951]
Ab=c[281]
A_=c[170]
X=c[203]
Ac=c[980]
Ad=c[978]
A0=c[979]
Ae=c[956]
Af=c[346]
R=c[338]
Ag=c[166]
U=c[326]
S=c[363]
Ah=c[954]
Ai=c[1001]
Aj=c[250]
Ak=c[614]
A1=c[301]
Al=c[202]
N=c[355]
H=c[350]
Am=c[263]
M=c[372]
An=c[228]
Ao=c[222]
Ap=c[201]
Aq=c[308]
A=a.updateHolder(c[32],A)
F=c[995]
E=c[57]
K=c[537]
Ar=c[996]
Y=c[997]
A2=c[1000]
Z=c[998]
As=c[999]
At=c[210]
Au=c[158]
Av=c[1002]
Aw=c[1003]
Ax=c[1004]
Ay=c[167]
Az=c[959]
A.bUI.prototype={
p(){return new A.bUZ()}}
A.bUZ.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.b,w)
v=this.d=new H.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
giW(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.c,w)
v=this.e=new H.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
m(){var x=this.gee(),w=$.a3()
x.k1$=w
x.id$=0
x=this.giW()
x.k1$=w
x.id$=0
this.R()},
ceo(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jO(u.d).length===0)return E.a1a(C.aE,F.dwh,v,K.AQ,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cK(u)
if(x==null)x=$.cJ()
u=w.a
return new O.qY(u.c.a.c,u.d,new A.imM(x),new A.imN(w),L.lf,v)},
cep(){return new Al.tm(new A.ini(this),new A.inj(this),null)},
cf(){var x=0,w=B.aq(y.H),v=this
var $async$cf=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cK(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fi(null)
return B.ao(null,w)}})
return B.ap($async$cf,w)},
h(d){return new B.bu(new A.is0(this),null,this.a.c.a.c,null)}}
A.aRV.prototype={
p(){return new A.c2N(this.$ti.l("c2N<1>"))}}
A.c2N.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.n_J(t,w.e,new A.jmq(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aQF.prototype={
p(){return new A.bVq()}}
A.bVq.prototype={
gcc(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.du()
v=O.ut(x.i(0,B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gcc()
x.k1$=$.a3()
x.id$=0
this.R()},
h(d){return new B.bu(new A.iuR(this),null,this.gcc(),null)}}
A.GH.prototype={
h(d){return B.bd(B.Q(B.bs(this.c,Ar.KD),null,null),24,null)}}
A.bhX.prototype={
h(d){var x,w,v=E.cK(d)
if(v==null)v=$.cJ()
x=C.d.ey(I.bl,new A.jt_(this))
w=x<0?0:x
return B.bd(new B.az(E.bnI(v.a,w),!0,null,null),12,null)}}
A.dyc.prototype={
h(d){var x=null,w=E.cK(d)
if(w==null)w=$.cJ()
return B.bd(new B.ac(new H.bk(w.a.cm,x,x,x,new B.lj(0,C.p)),C.R,x,x),10,x)}}
A.bRi.prototype={
h(d){var x,w,v=null,u=E.cK(d),t=(u==null?$.cJ():u).a
u=this.c
x=u?t.ry:v
w=u?v:Ab.e_(t.ry,-1,C.L,1)
u=u?new E.br_(!0,t.R8,v,v):v
return B.bd(new B.ac(new B.ah(x,v,w,C.y_,v,v,v,C.V),C.R,u,v),16,v)}}
A.cb1.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.cK(d)
if(q==null)q=$.cJ()
x=q.b
w=s.d
v=s.e
u=q.a.cY
t=y.p
return E.adX(new B.a4(!0,B.h(B.a([H.B(B.a([B.b2(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new H.at(1,C.T,B.d(w,r,r,r,r,r,r,r,r,r,x.a.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.CW.d7(V.a4),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),r),r,s.f,w+", "+v,r)}}
A.UG.prototype={
x7(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.P(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.X())
r.push(t.b.$1(t.a<x.length-1))}return E.exi(r,null,s)},
x6(){return this.x7(!0)},
h(d){var x=null
return B.h(B.a([E.W5(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),this.x7(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.edO.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cK(a8)
if(a7==null)a7=$.cJ()
x=a7.a
w=$.du()
v=B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0)
u=this.d
t=C.q.cs(C.d.aM(u,480,new A.lvN())+479,480)*480
s=this.c
r=a7.b.a
q=x.cY
p=B.d(s.aZ(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r.u(q),a6,a6,a6,a6,a6)
o=y.p
n=B.a([],o)
for(u=G.a_(u,0,y.S),m=J.P(u.a),u=u.b,l=new G.a0(m,u),k=y.O,j=this.e,i=x.cM,h=s.a===I.ao,g=w.a,f=w.b,w=w.c;l.B();){e=l.c
e=e>=0?new B.v(u+e,m.gF()):B.M(B.X())
d=e.a
a0=e.b
e=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
e=s.gct()[B.b7(e)-1]
a1=s.aZ(a0)
a2=""+d
a3=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
a4=(h?I.ci[B.b7(a4)-1]:s.gct()[B.b7(a4)-1])[0]}else{a4=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
a4=h?I.ci[B.b7(a4)-1]:s.gct()[B.b7(a4)-1]}a5=B.U(B.am(v),B.au(v),B.aF(v)+d,0,0,0,0)
a2=B.h(B.a([new H.bo(1,C.a8,new A.djh(a0/t,a3,new G.aw("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.zt(a5.a===g&&a5.b===f&&a5.c===w?i:q,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new G.aw("today-day-label-"+a2,k))],o),C.h,a6,C.b,C.j,8,C.c)
n.push(new H.bo(1,C.a8,new B.df(new B.h4(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.adX(B.h(B.a([p,H.R(H.B(n,C.k,Y.Ap,C.b,C.j,0,a6,a6),1)],o),C.k,a6,C.b,C.j,4,C.c),L.iS,a6,a6,a6)}}
A.djh.prototype={
h(d){var x=E.cK(d)
return new G.a6(new A.ifT(this,(x==null?$.cJ():x).a),null)}}
A.bmX.prototype={
gfq(){var x=this.d
return x===$?this.d=A4.Af(new A.lBm()):x},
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
return B.ae(E.cl4(null,new A.lB5(r),p,y.y),$async$cK)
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
bA(d){return this.bjy(d)},
bjy(d){var x=0,w=B.aq(y.H),v,u=this,t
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
dz(d){return this.cCA(d)},
cCA(d){var x=0,w=B.aq(y.H),v=this,u,t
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
if(w.f)if(!x.r)if(w.r===I.dd){w=w.as
w=(w==null?null:w.ghZ())===!0&&x.a.c.jH()}else w=v
else w=v
else w=v
if(w){A6.wP()
w=x.gfq()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.mzh(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
eo(){var x=0,w=B.aq(y.H),v=this,u
var $async$eo=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bA(I.bk),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===I.bk){u=v.a.c
u.fg(I.bk)
u.CW=0
u.W()}return B.ao(null,w)}})
return B.ap($async$eo,w)},
ic(){var x,w,v,u,t,s,r,q=this,p=q.a.c
if(!p.f||q.r||p.CW!=null)return
x=q.c
x.toString
p=new D.e(p.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.K)
for(v=0;v<4;++v){u=I.bK[v]
t=new D.e(q.a.c.b.b)
w.push(new E.Jr([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],new A.lC1(q,u),null,C.ap))}w.push(new E.Jr(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.nnc(q),null,C.ap))
w.push(new E.Jr(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.gis(),null,C.ap))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.eC()
w.push(new E.Jr(t,q.gij(),W.io(s,new B.cF(C.cX,!P.eC(),!1,!1,r,C.aO),!0),C.ap))}E.nBP(x,w,p)},
giM(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.glc()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.W6(E.wU(B.b2(K.SG,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.eC()
v=r+"  "+W.io(w,new B.cF(C.f9,!P.eC(),!1,!1,v,C.aO),!0)
v=E.W6(E.wU(B.b2(F.cCm,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,v,t),v)
r=v}return r},
kc(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a1a(B.a([E.kF(B.d(R.T(v).gi0(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dx3,!1,t,s.ge_(),!1)],y.p),t,x,K.Os,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(F.bhj)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bu(new A.lzL(this),null,this.a.c,null)}}
A.e3g.prototype={
h(d){var x,w=null,v=E.cK(d)
if(v==null)v=$.cJ()
x=v.a
return B.J(w,w,w,H.B(B.a([B.bd(new B.az(x.x1,!0,B.Q(B.b2(F.cCw,w,w,x.RG,w,w,w,w,w,w,w,20,w,w),w,w),w),32,w),new H.at(1,C.T,B.d("Stint",w,w,w,w,w,w,w,w,w,v.b.at,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aPR.prototype={
h(d){var x=null
return new B.a4(!0,new E.W0(this.d,x,36,x,x),x)}}
A.do6.prototype={
h(d){var x=null,w=E.cK(d)
if(w==null)w=$.cJ()
return B.J(x,x,x,new B.n(A7.ee,B.d(this.c,x,x,x,x,x,x,x,x,x,w.b.r.u(w.a.eG),x,x,x,x,x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.bM2.prototype={
p(){return new A.e2Y(new B.ak(null,y.t))}}
A.e2Y.prototype={
gfG(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oY()
w=O.uN(x,v.a.c,$.nHv())
w.dn()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfG().m()
this.R()},
h(d){return new B.bu(new A.krk(this),null,this.gfG().b,null)}}
A.cfr.prototype={
p(){var x=null,w=y.J
return new A.bmX(new H.cA(M.bu,$.a3()),new B.ak(x,y.r),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
var z=a.updateTypes(["Me(y)","~(k7)","y(h5)","PV(c)","~()","ex(c,E)","a6()","~(eD?)","bI<~>()","aVj()","PX(c)","adZ(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,dZ?,m,+(m,m,m,m)),y,jb))","b8(c,cA,~()?)","co(c,x)","ki<a8?>(c,b?)","ae8(c,~(),y)","aVf(c)","fj(c)","~(en)","~(em)","hr(c,E)","a6(c,b?)","ho(c,b?)","aQF(c)","kj<m>(c,E)","~(eQ)","m(eg)","~(eg)","m(r,fq)","UG(c,iD<aW>)","W4<~>(b(c))","a1c(b)","adW(c,b?)","PZ(dJ)","~(W<ep>)"])
A.imM.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.a.u(w.a.cY),C.a1,x,x,x,x)},
$S:58}
A.imN.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aX(t[5],u)
x=t[2]
w=x==="maya"?N.cw:N.fa
x=v.d0(x)
v=t[0]
return E.nL5(null,e.c,x,w,t[3],u,v)},
$S:z+11}
A.ini.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mn(x.d,d)},
$S:1}
A.inj.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.B(B.a([H.R(E.a1b(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.wU(F.dxt,f,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.co,x,C.b,C.j,8,x,x)},
$S:z+12}
A.is0.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bu(new A.irF(x,v),null,v,null)},
$S:11}
A.irF.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="Task details",a0="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a1="Estimate (minutes)",a2="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a3="Sch\xe4tzung (Minuten)",a4="Priority",a5="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a6="Priorit\xe4t",a7=this.a,a8=this.b,a9=a7.a.c.a.c.jO(a8.b.a),b0=a7.a.c.a.c,b1=b0.x===I.h7,b2=a8.b,b3=a8.c?a8.js(new D.e(b0.b.b)):C.dI,b4=new A.irS()
b0=a7.a
x=b0.c
w=E.aV4(C.aE,a7.git(),B.d(new D.e(x.a.c.b.b).j(d,a0,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e))
if(b1){x=a7.cep()
v=x
x=b0
b0=v}else{b0=x.c
b0.toString
x=P.eC()
x=W.io(b0,new B.cF(C.cX,!P.eC(),!1,!1,x,C.aO),!0)
b0=a8.ghZ()?a7.a.c.gij():e
u=a7.a
x=E.W6(E.Dv(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),F.dwB,!1,e,b0,!1),x)
b0=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(d,a0,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.B
q=y.p
s=B.a([E.mGU(x.gUg(),t,B.a([new E.tS(I.xx,new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),r),new E.tS(I.h7,new D.e(u).pW(a9.length),r)],y.V),s,y.m)],q)
if(b1)s.push(a7.ceo())
else{x=E.ez7(e,B.d(b2.a,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),K.Ot,e)
u=new D.e(a7.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a1b(e,!1,a7.gee(),!0,e,b3.v(0,"title"),e,e,e,e,e,e,e,u,e,1,e,!1,new A.ipo(a7,a8),e,e,e,e,e,e)
t=new D.e(a7.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a1b(e,!1,a7.giW(),!0,e,e,e,e,e,e,e,e,e,t,e,7,3,!1,new A.ipp(a7,a8),e,e,e,e,e,e)
r=$.du()
p=new D.e(a7.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
o=B.U(2020,1,1,0,0,0,0)
n=B.U(2040,12,31,0,0,0,0)
n=E.n_w(r,b3.v(0,"due"),o,p,n,a8.gqV(),b2.f)
p=new D.e(a7.a.c.a.c.b.b).j(a1,a2,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a3)
o=b3.v(0,"estimate")
r=C.q.H(b2.r,5,480)
o=b4.$3$error(p,new B.a7(C.F,e,e,new B.u(220,e,E.n_G(480,5,new A.ipr(a8,b2),new D.e(a7.a.c.a.c.b.b).j(a1,a2,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a3),5,r),e),e),o)
r=a7.a.c.a.c.b.b
p=new D.e(r).j(a4,a5,"\u512a\u5148\u5ea6",a6)
r=new D.e(r).j(a4,a5,"\u512a\u5148\u5ea6",a6)
m=y.W
l=B.cs([b2.w],m)
k=B.a([],y.u)
for(j=y.C,i=0;i<3;++i){h=L.jc[i]
g=new D.e(a7.a.c.a.c.b.b)
k.push(new E.tS(h,[g.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),g.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),g.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][h.a],j))}r=b4.$2(p,E.mGQ(!0,new A.ips(a8,b2),k,l,r,m))
p=new D.e(a7.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
m=B.a([],q)
for(l=b2.x.a,i=0;i<3;++i){f=I.hU[i]
k=new D.e(a7.a.c.a.c.b.b)
m.push(new E.bqZ(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][f.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),l.k(0,f),new A.ipt(a8,f),e))}p=b4.$2(p,new B.a7(C.F,e,e,A1.i4(m,M.au,8,8),e))
m=a7.a.c.a.c.b.b
l=b2.z
q=B.a([new B.a7(C.F,e,e,x,e),u,t,new G.a6(new A.ipu(a7,b3,b2,a8),e),n,o,r,p,new B.a7(C.F,e,e,E.ewe(e,B.d(new D.e(m).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new A.ipv(a8,b2),e,!1,b2.y),e),new B.a7(C.F,e,e,E.n_P(new D.e(m).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),new A.ipw(a8,b2),e,l),e)],q)
if(l){x=b2.Q
q.push(new B.a7(C.F,e,e,E.mGX(new D.e(a7.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.ipx(a8),new R.eD(C.q.cs(x,60),C.q.a6(x,60),0)),e))}C.d.D(s,q)}return H.pY(!1,A.ae_(B.h(s,C.k,e,C.b,C.j,24,C.c),b0,672,!0,w),new A.ipy(a7),y.X)},
$S:z+14}
A.irS.prototype={
$3$error(d,e,f){var x=null
return E.Hd(e,x,!0,x,f,x,x,x,x,d,x)},
$2(d,e){return this.$3$error(d,e,null)},
$S:346}
A.ipy.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.ipo.prototype={
$1(d){return this.b.pi(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ipp.prototype={
$1(d){return this.b.pd(d,this.a.a.c.a.c.b.b)},
$S:1}
A.ipu.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a1(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=u.v(0,"project")
s=m.c
r=y.s
q=B.a([],r)
for(p=0;p<3;++p)q.push(I.bl[p].a)
o=m.d
n=y.N
q=E.mGJ(x.a.c.a.c.gl0(),t,l,v,new A.inO(o,s),q,s.d,n)
v=new D.e(x.a.c.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=u.v(0,"assignee")
t=new D.e(x.a.c.a.c.b.b).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
r=B.a([],r)
for(p=0;p<5;++p)r.push(I.bT[p].a)
return H.bf(M.K,B.a([new B.u(k,l,q,l),new B.u(k,l,E.mGJ(x.a.c.a.c.gkZ(),u,t,v,new A.inP(o,s),r,s.e,n),l)],y.p),M.au,C.y,M.K,24,16,l)},
$S:z+5}
A.inO.prototype={
$1(d){var x=this.a
x.b=this.b.oV(d)
x.W()
return null},
$S:1}
A.inP.prototype={
$1(d){var x=this.a
x.b=this.b.oS(d)
x.W()
return null},
$S:1}
A.ipr.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oT(C.i.a3(d))
x.W()}},
$S:92}
A.ips.prototype={
$1(d){var x=this.a
x.b=this.b.oU(d.gai(d))
x.W()
return null},
$S:z+34}
A.ipt.prototype={
$1(d){return this.a.nS(this.b)},
$S:3}
A.ipv.prototype={
$1(d){var x=this.a
x.b=this.b.ns(d===!0)
x.W()
return null},
$S:25}
A.ipw.prototype={
$1(d){var x=this.a
x.b=this.b.nJ(d)
x.W()
return null},
$S:3}
A.ipx.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=x.b.oW(d.a*60+d.b)
x.W()}},
$S:z+7}
A.jWc.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d))},
$S:4}
A.kZ0.prototype={
$1(d){var x=this.a.f.gba()
return x==null?null:x.iQ()},
$S:90}
A.kZ_.prototype={
$1(d){return A.mSZ(new A.kYz(this.a))},
$S:97}
A.kYz.prototype={
$1(d){var x=this.a
return new B.bu(new A.kYl(x),null,x.a.c,null)},
$S:136}
A.kYl.prototype={
$2(d,e){return new G.a6(new A.kY7(this.a),null)},
$S:z+21}
A.kY7.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.wk(new A.kXH(w,x),new A.kXJ(),new A.kXK(w),new A.kXL(w,x),462,new A.kXM(w),v,null,y.N)},
$S:z+24}
A.kXM.prototype={
$1(d){if(d==null)this.a.a.c.fi(null)},
$S:62}
A.kXL.prototype={
$1(d){var x=this.a
return x.gfq().rZ(A.o5E(x),this.b)},
$S:7}
A.kXJ.prototype={
$1(d){return E.mGN(d,null,y.H)},
$S:z+30}
A.kXH.prototype={
$2(d,e){var x=this.a
return x.gfq().rP(new G.a6(new A.kWX(e,x),null),this.b)},
$S:87}
A.kWX.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bUI(this.b,x,new G.aw(x,y.O))}return x},
$S:10}
A.kXK.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.aV4(C.aE,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.es&&t.gjx().length!==0
x=B.b2(F.cCv,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.ae_(A.obB(Am.pG(E.a1a(C.aE,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),K.AQ,w),!1,!1,!1,t)),v,v,!1,s)},
$S:z+10}
A.kSE.prototype={
$0(){return A.nmK(this.a)},
$S:0}
A.kU0.prototype={
$1(d){return d.lk()},
$S:z+1}
A.kVe.prototype={
$2(d,e){var x=null
return E.n_r(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kVj(e),!0)},
$S:282}
A.kVj.prototype={
$1(d){return this.a.$0()},
$S:3}
A.kWv.prototype={
$1(d){var x=this.a.a.c
new A.kV1(d).$1(x.c)
x.W()
return null},
$S:1}
A.kV1.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.kWw.prototype={
$0(){return this.a.a.c.pk()},
$S:0}
A.kWx.prototype={
$0(){var x=this.a.a.c
new A.kV0().$1(x.c)
x.W()
return null},
$S:0}
A.kV0.prototype={
$1(d){return d.a=L.fo},
$S:z+1}
A.kWy.prototype={
$0(){var x=this.a.a.c
new A.kV_(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kV_.prototype={
$1(d){return d.d=d.d.e3(B.cs([this.a],y.X))},
$S:z+1}
A.kWz.prototype={
$0(){var x=this.a.a.c
new A.kUZ(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kUZ.prototype={
$1(d){return d.e=d.e.e3(B.cs([this.a],y.X))},
$S:z+1}
A.kWB.prototype={
$0(){return this.a},
$S:z+9}
A.kWC.prototype={
$2(d,e){var x=this.a,w=x[e]
return new G.co(A.o4E(this.b,w,e<x.length-1),new G.aw("task-frame-row-"+w.a,y.O))},
$S:z+13}
A.kNC.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mG(v.a):x.dz(v)},
$S:0}
A.kND.prototype={
$0(){var x=this.a,w=this.b
return A.blt(x,w,new A.kNc(x,w,this.c))},
$S:0}
A.kNc.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c.y)},
$S:0}
A.kNE.prototype={
$0(){return A.nmz(this.a,this.b)},
$S:0}
A.kMD.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.kME.prototype={
$1(d){return d.y},
$S:z+2}
A.kMF.prototype={
$0(){var x=this.a,w=this.b
return A.blt(x,w,new A.kM9(x,w,this.c))},
$S:0}
A.kM9.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c)},
$S:0}
A.kMG.prototype={
$0(){return A.e8q(this.a,this.b)},
$S:0}
A.kMH.prototype={
$0(){return A.nmz(this.a,this.b)},
$S:0}
A.kNY.prototype={
$3(d,e,f){var x=this.a
return E.W6(E.wU(F.dws,e,null,x,null),x)},
$S:z+15}
A.kTN.prototype={
$0(){var x=this.a,w=x.a.c.p0(this.b),v=x.gfq(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.mzh(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.kTC(x,w))},
$S:0}
A.kTC.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pg(this.b)
x.z=w.giY()
x.W()
return null},
$S:0}
A.kTi.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=I.bl[w]
t.push(new E.Me(new B.N(D.aX(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.GH(new A.bhX(v.a,u),u),u,u,new A.kT7(d,v),!1,u))}return E.exi(t,u,u)},
$S:z+16}
A.kT7.prototype={
$0(){B.aC(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.kTj.prototype={
$0(){return this.a.a.c.oR(this.b,this.c)},
$S:0}
A.kSm.prototype={
$0(){return A.kOy(this.a)},
$S:8}
A.kQQ.prototype={
$1(d){return new Aj.fj(new A.kQv(this.a,this.b),null)},
$S:z+17}
A.kQv.prototype={
$2(d,e){return B.h(B.a([new G.a6(new A.kQ2(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.kQ2.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gT()
w=e.b/(x==null?C.w:x).a1(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.G)
for(q=y.j,p=0;p<3;++p){o=L.j3[p]
n=new D.e(x.a.c.b.b)
r.push(new E.yN(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.eyD(r,u,new A.kPA(t,q),s,y.b3)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.E)
for(m=y.d,p=0;p<3;++p){o=L.j9[p]
l=new D.e(x.a.c.b.b)
n.push(new E.yN(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.eyD(n,u,new A.kPB(t,q),r,y.cL)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(I.bl[p].a)
l=x.a.c
k=y.N
m=E.mGI(j,j,l.gl0(),r,new A.kPC(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(I.bT[p].a)
return H.bf(M.K,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.mGI(j,j,x.a.c.gkZ(),l,new A.kPE(t,q),n,j,t.d,k),j)],y.p),M.au,C.y,M.K,16,24,j)},
$S:z+5}
A.kPA.prototype={
$1(d){return this.b.$1(new A.kOY(this.a,d))},
$S:z+18}
A.kOY.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kPB.prototype={
$1(d){return this.b.$1(new A.kOW(this.a,d))},
$S:z+19}
A.kOW.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kPC.prototype={
$1(d){return this.b.$1(new A.kOV(this.a,d))},
$S:19}
A.kOV.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kPE.prototype={
$1(d){return this.b.$1(new A.kOU(this.a,d))},
$S:19}
A.kOU.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kQP.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Jq(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.kQw(w,d),!1),E.Dv(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.kQx(this.a,w,d),!1)],y.p)},
$S:214}
A.kQw.prototype={
$0(){A.nmK(this.a)
this.b.$0()},
$S:0}
A.kQx.prototype={
$0(){var x=this.b.a.c
new A.kQ3(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.kQ3.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.lFl.prototype={
$2(d,e){var x=null
return H.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+20}
A.lN8.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lN9.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.lMF(d,u.e))
if(r==null)r=C.aE
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cH(r)
if(v.gag(r)>1)C.d.D(w,v.qr(r,v.gag(r)-1))
w.push(E.Jq(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,t,new A.lMG(d),!1))
if(v.gf8(r))w.push(v.gb7(r))
return E.br4(w,x,s)},
$S:z+3}
A.lMF.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lMG.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.l9j.prototype={
$0(){return new G.a6(new A.l9_(this.a,this.b,this.c),null)},
$S:z+6}
A.l9_.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(H.B(B.a([H.R(i,1),new B.u(280,n,A.nnb(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nnb(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.cK(m)
x=(m==null?$.cJ():m).b
m=h.c
m.toString
m=E.cK(m)
if(m==null)m=$.cJ()
i=h.a.c
w=i.jd(i.Q)
i=h.a.c
v=i.b.e
u=Ao.vv(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gT()
t=(i==null?C.w:i).a1(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gna()
q=E.n_z(n,s,n,u.b,n,new D.e(i).pI(w,v),160*C.i.H(t,1,1.6),u.a,r)
m=m.a.cY
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.a.u(m),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aZ(v),n,n,n,n,n,n,n,n,n,x.ch,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).pj(w,v),n,n,n,n,n,n,n,n,n,x.r.u(m),n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(H.B(B.a([q,H.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.o73(h,h.a.c.Q))
i=A.nnc(h)
m.push(E.Dv(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),K.a8M,!1,n,i,!1))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.o6d(h,l)
m=l?H.B(B.a([H.R(m,2),H.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.o2G(h)
if(m==null){m=B.a([new X.hS(A.nle(h),150,8,n),A.nkU(h)],k)
if(o!=null)m.push(o)
m.push(A.nkB(h,220))}else{i=B.aL(A.nle(h),y.l)
if(o!=null)i.push(o)
m=B.a([new X.hS(i,150,8,n),new X.hS(B.a([A.nkU(h),A.nkB(h,Math.max(220,m*7/12-43))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.l3G.prototype={
$0(){return this.a.a.c.jY(-1)},
$S:0}
A.l3I.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cK(p)
x=(p==null?$.cJ():p).b.a
p=this.b
w=B.bc(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gT()
t=Ap.k8(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).pn(q.Q,!0)
return B.d(t<=e.b?p:C.A.ka(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:96}
A.l3J.prototype={
$0(){return this.a.a.c.jY(1)},
$S:0}
A.l3_.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d.nY(0,y.k))
x.W()
return null},
$S:1571}
A.l2Z.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:89}
A.l4M.prototype={
$0(){return A.l3U(this.a)},
$S:8}
A.l4t.prototype={
$1(d){return new A.aQF(this.a.a.c,this.b)},
$S:z+23}
A.l4s.prototype={
$1(d){var x=null
return B.a([E.Dv(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.a8M,!1,x,new A.l4c(this.a,d),!1)],y.p)},
$S:202}
A.l4c.prototype={
$0(){var x=this.a.gba()
x=x==null?null:x.a.c.oO(x.gcc())
if(x===!0)this.b.$1(!0)},
$S:0}
A.l53.prototype={
$0(){return A.l8p(this.a)},
$S:8}
A.l8T.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.br4(B.a([E.Jq(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.l8A(d),!1),E.Dv(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.l8B(d),!1)],y.p),x,v)},
$S:z+3}
A.l8A.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.l8B.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.l2H.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t)
return B.J(w,!0,w,E.vI(w,new A.l2r(t,x.d,v,x.e,u,x.f,x.r),!1,w,B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,u.$1(t)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:225}
A.l2r.prototype={
$0(){return this.biK()},
biK(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:p={}
o=v.a
p.a=o
u=v.b
t=u.c
t.toString
s=v.c
r=v.r
x=2
return B.ae(A.lMj(new A.l2e(p,u,r),new A.l2f(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.l2f.prototype={
$1(d){var x=this,w=x.f
return new A.aRV(x.b,x.c,x.d,x.e,new A.l26(x.a,w),null,w.l("aRV<0>"))},
$S(){return this.f.l("aRV<0>(c)")}}
A.l26.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.l2e.prototype={
$1(d){var x=null
return B.a([E.Dv(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.l27(this.a,d),!1)],y.p)},
$S(){return this.c.l("Y<b>(~([0?]))")}}
A.l27.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.l6m.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.d0("maya"),t=B.d(v.a.c.d0("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.vI(new A.aPR(u,x),x,!1,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.l6n.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=B.b2(F.cCp,x,x,this.b,x,x,x,x,x,x,x,x,x,x)
s=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.J(x,!0,x,E.vI(new A.GH(q,x),A.o6v(t),!1,x,s,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:225}
A.l6o.prototype={
$1(d){var x=this.a
new A.l63(x,d).$0()
x.W()
return null},
$S:z+25}
A.l63.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.l6p.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).wo(d)},
$S:4}
A.l6q.prototype={
$1(d){var x=this.a
new A.l62(x,d).$0()
x.W()
return null},
$S:9}
A.l62.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.l6r.prototype={
$1(d){return d.c},
$S:z+26}
A.l6s.prototype={
$1(d){var x=this.a
new A.l61(x,d).$0()
x.W()
return null},
$S:z+27}
A.l61.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.l6t.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:304}
A.l6u.prototype={
$1(d){var x=this.a
new A.l6_(x,d).$0()
x.W()
return null},
$S:3}
A.l6_.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.l6v.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:z+28}
A.l6x.prototype={
$1(d){var x=this.a
new A.l5Z(x,d).$0()
x.W()
return null},
$S:9}
A.l5Z.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.l8f.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,H.B(B.a([A.n_A(B.d(w?"Cmd":"Ctrl",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),A.n_A(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))],y.p),C.h,x,C.b,C.f,4,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:170}
A.l6y.prototype={
$1(d){var x=null
return E.vI(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"),x)},
$S:z+0}
A.l6z.prototype={
$1(d){var x=null
return E.vI(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"),x)},
$S:z+0}
A.l6A.prototype={
$1(d){var x=null
return E.vI(F.fdJ,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.l6B.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=H.B(B.a([H.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),H.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jmq.prototype={
$1(d){var x=this.a
x.n(new A.jmi(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jmi.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iuR.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcc(),p=q.f?q.js(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.r4(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=B.a([E.n_x($.du(),p.v(0,"start"),m,u,o,l,q.gpQ(),n),new B.a7(C.F,u,u,A.oc8(r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iuy(t)),u)],y.p)
x=p.v(0,"end")
if(x!=null)n.push(new A.do6(x,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.x)
for(l=y.F,w=0;w<3;++w){v=I.bl[w]
m.push(new E.yN(v.a,D.aX(v.b,s),l))}n.push(E.eyD(m,o,new A.iuz(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
n.push(E.a1b(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iuA(t),u,u,u,u,u,u))
return B.h(n,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iuy.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iu6(x,d).$0()
w.W()
return null},
$S:2}
A.iu6.prototype={
$0(){return this.a.gcc().c=this.b},
$S:0}
A.iuz.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iu5(x,d).$0()
w.W()
return null},
$S:1}
A.iu5.prototype={
$0(){return this.a.gcc().d=this.b},
$S:0}
A.iuA.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.iu4(x,d).$0()
w.W()
return null},
$S:1}
A.iu4.prototype={
$0(){return this.a.gcc().e=this.b},
$S:0}
A.lFT.prototype={
$1(d){if(d!=null)this.a.$1(d.a*60+d.b)},
$S:z+7}
A.lp6.prototype={
$0(){return new G.a6(new A.lo8(this.a),null)},
$S:z+6}
A.lo8.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gT()
x=(a3==null?C.w:a3).a1(1)
w=a5.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===I.ao?"\u060c ":" \xb7 "
a3=this.a
t=a3.a.c.gnR()
s=new D.e(a3.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
A.eaf(a3,1)
r=y.Y
q=B.a([],r)
if(t.length===0)q.push(new A.lnA(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lnB(a3,t[o]))
q.push(new A.lnC(a3,t))
n=new A.UG(s,q,Ah.iT)
m=a3.a.c.god()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
A.eaf(a3,v?3:2)
q=B.a([],r)
if(m.length===0)q.push(new A.lnD(a3))
for(p=G.a_(m,0,y._),l=J.P(p.a),p=p.b,k=new G.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.X())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lnE(j,a3))}q.push(new A.lnF(a3))
h=new A.UG(s,q,Z.o9)
g=a3.a.c.gmX()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
A.eaf(a3,v?4:5)
q=B.a([],r)
if(g.length===0)q.push(new A.lnG(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lnH(g[o],a3))
f=new A.UG(s,q,Z.oa)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
A.eaf(a3,v?2:3)
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lnI(I.bT[o],a3))
e=new A.UG(s,r,Z.n5)
s=a3.a.c.jF(I.iX)
d=O.lr(new A.lnK(a3,v,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.los()
a0=new G.co(A.o8J(a3),a3.w)
a1=new G.co(A.o9b(a3),a3.y)
r=a3.a.c.b.b
q=$.du()
p=new D.e(r).gct()[B.b7(q)-1]
l=r===I.ao?"\u060c ":" \xb7 "
q=new D.e(r).hK(q)
r=a3.c
r.toString
r=E.cK(r)
if(r==null)r=$.cJ()
k=a3.c
k.toString
k=E.cK(k)
if(k==null)k=$.cJ()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.a.u(k.a.cY),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.cK(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.cJ():q).b.cx,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([U.lN(a2,B.a([new U.fn(a2,a2,B.a([a0,C.an,a1],p))],y.T),Y.nR,S.dB,S.fG),A.o89(a3,n,e,t.length!==0),H.B(B.a([H.R(s.$1(B.a([h,f],p)),1),H.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.jp(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:10}
A.lnA.prototype={
$1(d){var x=null
return E.vI(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:55}
A.lnB.prototype={
$1(d){return A.o8m(this.a,this.b,d)},
$S:55}
A.lnC.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:new D.e(v).oa(new B.aV(t,new A.lm9(),B.aM(t).l("aV<1>")).gag(0),t.length)
v=v==null?x:B.d(v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.vI(F.fdI,new A.lma(w),!1,v,u,x,x)},
$S:z+0}
A.lm9.prototype={
$1(d){return d.y},
$S:z+2}
A.lma.prototype={
$0(){return this.a.bA(I.dd)},
$S:0}
A.lnD.prototype={
$1(d){var x=null
return E.vI(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:55}
A.lnE.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aX(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.vI(new A.GH(new A.bhX(w,t),new G.aw("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nQ(q)+A.mQC(s)+s.a.c.ca(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,t)},
$S:55}
A.lnF.prototype={
$1(d){var x=null,w=this.a
return E.vI(F.fdz,new A.lm8(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.lm8.prototype={
$0(){return this.a.bA(I.fm)},
$S:0}
A.lnG.prototype={
$1(d){var x=null
return E.vI(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:55}
A.lnH.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aX(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.vI(new A.GH(F.dxH,new G.aw("today-later-lead-"+w.a,y.O)),new A.lm7(v,w),!1,B.d(new D.e(u).gct()[B.b7(w.f)-1]+A.mQC(v)+v.a.c.ca(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.lm7.prototype={
$0(){return this.a.dz(this.b)},
$S:0}
A.lnI.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aX(u,q)
q=B.d(D.aX(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jq(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aX(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.vI(new A.aPR(x,new G.aw("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v,v)},
$S:z+0}
A.lnK.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this.a,p=new D.e(q.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten")
A.eaf(q,this.b?5:4)
x=B.a([],y.Y)
if(J.fd(q.a.c.z.a[0]))x.push(new A.lm5(q))
for(w=G.a_(q.a.c.z.a[0],0,y.n),v=J.P(w.a),w=w.b,u=new G.a0(v,w),t=this.c;u.B();){s={}
r=u.c
r=r>=0?new B.v(w+r,v.gF()):B.M(B.X())
s.a=s.b=null
s.b=r.a
s.a=r.b
x.push(new A.lm6(s,q,t,e))}return new A.UG(p,x,As.qj)},
$S:z+29}
A.lm5.prototype={
$1(d){var x=null
return E.vI(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:55}
A.lm6.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=K.Fm
break
case 1:x=F.az7
break
case 2:x=K.a8a
break
case 3:x=K.Fn
break
default:x=t}x=B.b2(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).lf(q,v.d0(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aX(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).ph(s,q)
return E.vI(new A.GH(x,new G.aw("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.kn(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t,t)},
$S:z+0}
A.los.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lgt.prototype={
$3$level(d,e,f){var x=f?S.fG:S.mj
return U.lN(null,B.a([new U.fn(null,null,B.a([d,C.an,e],y.p))],y.T),Y.nR,S.dB,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:176}
A.liu.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.liN.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.cl4(null,new A.ljn(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oe(u)
t.z=s.giY()
t.W()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.ljn.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a,m=B.d(n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),l=p.b,k=B.a([E.Jq(B.d(new D.e(l.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,new A.lj4(d),!1)],y.p),j=p.c,i=C.i.H(j,1,1.6)
j=j>1.4?4:6
x=new D.e(l.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.K)
for(v=p.d,u=v.length,t=y.s,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=l.a.c
w.push(new E.Jr(D.aX(r.b,q.b.b),new A.lj5(d,r),o,B.a([q.ca(r.d)],t)))}return E.br4(k,B.J(o,o,o,new B.t(new B.E(0,1/0,0,52*i*j),E.n_u(!0,w,o,x,o),o),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o),m)},
$S:z+3}
A.lj4.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lj5.prototype={
$0(){B.aC(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lhT.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.e3(s.a)
x=new D.e(t).or(s)
u=new D.e(u.a.c.b.b).p6(x)
t=w.e
t=w.d?t.cM:t.cY
return new B.i5(B.J(v,v,v,A8.cL(C.F,B.d(x,L.ju,v,v,v,v,v,v,v,v,w.c.cy.cF(t,V.a4),v,C.U,v,v,v),A9.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.liv.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.liw.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Dv(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dwF,!1,A0.hN,s.goE(),!1)
s=u.b.length===0
x=s?t:u.c
w=E.kF(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dwb,!1,A0.i0,x,!1)
if(u.d)v=A_.tH(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Dv(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dx2,!1,t,s,!1)}s=e.d<1/0?C.a8:C.T
return B.h(B.a([new H.at(1,s,u.e,t),v],y.p),C.k,t,C.cQ,C.f,12,C.c)},
$S:16}
A.lkY.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gT()
x=(o==null?C.w:o).a1(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj9().length)
t=new D.e(o.a.c.b.b).aZ(this.b)
v=o.a.c.b.b
s=new A.cb1(F.a8f,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lkR(o),A2.xN)
r=new A.cb1(K.Fn,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lkJ(o),A2.xO)
q=new A.edO(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new A5.e6(H.B(B.a([H.R(s,1),H.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(H.R(q,1))
else o.push(new B.u(p,148*C.i.H(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lkR.prototype={
$0(){return this.a.bA(I.dd)},
$S:0}
A.lkJ.prototype={
$0(){return this.a.bA(I.fm)},
$S:0}
A.lgO.prototype={
$0(){var x=this.b
return this.a.a.c.iU(B.a([x.a],y.s),!x.y)},
$S:0}
A.jt_.prototype={
$1(d){return d.a===this.a.c},
$S:104}
A.lvN.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ifT.prototype={
$2(d,e){var x,w,v=null,u=B.a([],y.p),t=this.a,s=t.c
if(s>0){x=e.d
w=this.b
u.push(new B.u(16,C.i.H(x*s,2,x-1),new B.az(Ag.rr(E.bnI(w,0),B.a([w.x2],y.a),3),!0,v,v),v))}s=this.b
u.push(new B.u(24,1,new B.az(t.d?s.Q:s.as,!0,v,v),v))
return B.h(u,C.h,v,C.dr,C.j,0,C.c)},
$S:16}
A.lBm.prototype={
$1(d){return new E.a1c(d,null)},
$S:z+31}
A.lB5.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.br4(B.a([E.Jq(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lAM(d),!1),E.kF(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,!0,x,new A.lAN(d),!1),E.Dv(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lAO(d),!1)],y.p),u,v)},
$S:z+3}
A.lAM.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lAN.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.lAO.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.lC1.prototype={
$0(){return this.a.bA(this.b)},
$S:0}
A.lzL.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.ae_(E.a1a(B.a([E.Dv(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lzu(h),!1)],y.p),k,k,K.aiU,x),k,k,!0,k)}g=B.a([],y.L)
for(x=G.a_(B.a([new B.v(h.w,N.aF),new B.v(h.x,N.br),new B.v(h.y,N.br),new B.v(h.z,N.aF)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.X())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a1d(s.a,new D.e(u).gkn()[t].a,new D.e(u).gkn()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.P)
for(r=0;r<4;++r){u=I.bK[r].a
q=F.dG6[u]
p=new D.e(h.a.c.b.b)
v.push(new E.Hc(new B.c1(q,k,k,k,k,k,k,k,k,k,k,k,k,k),[p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u]))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.d0(j)
n=h.a.c.d0(j)
m=B.d(h.a.c.d0(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.vI(new A.aPR(n,k),new A.lzv(h),!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.o9v(h)
break
case 1:o=A.o5R(h)
break
case 2:o=A.o6N(h)
break
case 3:o=A.o6A(h)
break
default:o=k}return E.n_V(new E.aVh(v,q.a,new A.lzw(h),o,k,!1,F.fgd,u,p==null,k),x.gpS(),w,g)},
$S:142}
A.lzu.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fg(I.bk)
return null},
$S:0}
A.lzw.prototype={
$1(d){return this.a.bA(I.bK[d])},
$S:2}
A.lzv.prototype={
$0(){return this.a.bA(I.pe)},
$S:0}
A.krk.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfG().b,u=new A.krl(w),t=new A.krm(v),s=t.$1(C.ad),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ad
break
case 2:q=C.I
break}return E.n_p(q,new A.krh(w,v),r,!1,x,new B.lI(v.b.b,x,x),x,new A.kri(u),new A.krj(u),L.ib,s,"Stint")},
$S:z+32}
A.krl.prototype={
$1(d){var x=this.a
return new A.cfr(x.gfG(),x.e)},
$S:7}
A.krm.prototype={
$1(d){var x=this.a,w=E.nCj(x.r,x.f,d)
if(x.c)return w.lB(Az.hK)
return w},
$S:z+33}
A.kri.prototype={
$1(d){return B.a([A.mSZ(this.a)],y.f)},
$S:149}
A.krj.prototype={
$1(d){return A.mSZ(this.a)},
$S:97}
A.krh.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c4(q)
q=r.oX(!0,q)
r=this.a
x=B.ay(y.q,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cF(C.cX,!u,!1,!1,u,C.aO),new A.krf(r))}e.toString
return new O.ho(s,B.hm(Ay.Ed(new Af.hv(x,e,t),new A.krg(r)),q),t)},
$S:z+22}
A.krg.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.ic()},
$S:0}
A.krf.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.hz()},
$S:0}
A.lNL.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:130};(function installTearOffs(){var x=a._instance_0u
x(A.bUZ.prototype,"git","cf",8)
var w
x(w=A.bmX.prototype,"gij","hz",4)
x(w,"gis","eo",8)
x(w,"glc","ic",4)})();(function inheritance(){var x=a.inheritMany
x(B.k,[A.bUI,A.aRV,A.aQF,A.bM2,A.cfr])
x(B.l,[A.bUZ,A.c2N,A.bVq,A.bmX,A.e2Y])
x(B.dW,[A.imM,A.imN,A.is0,A.irF,A.ipy,A.ipu,A.kYl,A.kY7,A.kXH,A.kWX,A.kVe,A.kWC,A.kQv,A.kQ2,A.lFl,A.l9_,A.l3I,A.l6v,A.l6B,A.iuR,A.lo8,A.lnK,A.liv,A.liw,A.lkY,A.lvN,A.ifT,A.lzL,A.krk,A.krh])
x(B.da,[A.ini,A.inj,A.irS,A.ipo,A.ipp,A.inO,A.inP,A.ipr,A.ips,A.ipt,A.ipv,A.ipw,A.ipx,A.jWc,A.kZ0,A.kZ_,A.kYz,A.kXM,A.kXL,A.kXJ,A.kXK,A.kU0,A.kVj,A.kWv,A.kV1,A.kV0,A.kV_,A.kUZ,A.kMD,A.kME,A.kNY,A.kTi,A.kQQ,A.kPA,A.kPB,A.kPC,A.kPE,A.kQP,A.kQ3,A.lN8,A.lN9,A.lMF,A.l3_,A.l2Z,A.l4t,A.l4s,A.l8T,A.l2H,A.l2f,A.l26,A.l2e,A.l6m,A.l6n,A.l6o,A.l6p,A.l6q,A.l6r,A.l6s,A.l6t,A.l6u,A.l6x,A.l8f,A.l6y,A.l6z,A.l6A,A.jmq,A.iuy,A.iuz,A.iuA,A.lFT,A.lnA,A.lnB,A.lnC,A.lm9,A.lnD,A.lnE,A.lnF,A.lnG,A.lnH,A.lnI,A.lm5,A.lm6,A.los,A.lgt,A.liu,A.ljn,A.lhT,A.jt_,A.lBm,A.lB5,A.lzw,A.krl,A.krm,A.kri,A.krj,A.lNL])
x(B.dS,[A.kSE,A.kWw,A.kWx,A.kWy,A.kWz,A.kWB,A.kNC,A.kND,A.kNc,A.kNE,A.kMF,A.kM9,A.kMG,A.kMH,A.kTN,A.kTC,A.kT7,A.kTj,A.kSm,A.kOY,A.kOW,A.kOV,A.kOU,A.kQw,A.kQx,A.lMG,A.l9j,A.l3G,A.l3J,A.l4M,A.l4c,A.l53,A.l8A,A.l8B,A.l2r,A.l27,A.l63,A.l62,A.l61,A.l6_,A.l5Z,A.jmi,A.iu6,A.iu5,A.iu4,A.lp6,A.lma,A.lm8,A.lm7,A.liN,A.lj4,A.lj5,A.lkR,A.lkJ,A.lgO,A.lAM,A.lAN,A.lAO,A.lC1,A.lzu,A.lzv,A.krg,A.krf])
x(B.j,[A.GH,A.bhX,A.dyc,A.bRi,A.cb1,A.UG,A.edO,A.djh,A.e3g,A.aPR,A.do6])})()
B.ct(b.typeUniverse,JSON.parse('{"bUI":{"k":[],"b":[]},"aRV":{"k":[],"b":[]},"aQF":{"k":[],"b":[]},"bVq":{"l":["aQF"]},"UG":{"j":[],"b":[]},"bmX":{"l":["cfr"]},"bM2":{"k":[],"b":[]},"cfr":{"k":[],"b":[]},"bUZ":{"l":["bUI"]},"c2N":{"l":["aRV<1>"]},"GH":{"j":[],"b":[]},"bhX":{"j":[],"b":[]},"dyc":{"j":[],"b":[]},"bRi":{"j":[],"b":[]},"cb1":{"j":[],"b":[]},"edO":{"j":[],"b":[]},"djh":{"j":[],"b":[]},"e3g":{"j":[],"b":[]},"aPR":{"j":[],"b":[]},"do6":{"j":[],"b":[]},"e2Y":{"l":["bM2"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eQ"),C:x("tS<ep>"),B:x("tS<uc>"),D:x("tS<wG>"),F:x("yN<m>"),d:x("yN<em>"),j:x("yN<en>"),k:x("aW"),I:x("e5"),K:x("o<Jr>"),P:x("o<Hc>"),Z:x("o<yM>"),u:x("o<tS<ep>>"),V:x("o<tS<uc>>"),A:x("o<tS<wG>>"),x:x("o<yN<m>>"),E:x("o<yN<em>>"),G:x("o<yN<en>>"),z:x("o<PY>"),o:x("o<Mf>"),L:x("o<a1d>"),a:x("o<f>"),R:x("o<fC>"),e:x("o<cO>"),c:x("o<di>"),U:x("o<+(dO<l<k>>,jv)>"),f:x("o<d6<@>>"),s:x("o<m>"),T:x("o<fn>"),p:x("o<b>"),Y:x("o<b(y)>"),r:x("ak<fk>"),J:x("ak<l<k>>"),g:x("ak<bVq>"),t:x("ak<bmX>"),w:x("eS"),W:x("ep"),b:x("+(dO<l<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aW,p6,x,m,+(m,m,m,m))"),_:x("+date,end,id,note,project,start(aW,x,m,+(m,m,m,m),m,x)"),q:x("fY"),aa:x("eg"),N:x("m"),cL:x("em"),b3:x("en"),m:x("uc"),aG:x("wG"),v:x("lO<m>"),O:x("aw<m>"),l:x("b"),h:x("b(y)"),y:x("y"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
F.bhj=new E.ae2(null,56,null)
F.cC7=new B.i(57367,"CarbonIcons","carbon_ui",!1)
F.cCd=new B.i(57397,"CarbonIcons","carbon_ui",!1)
F.cCe=new B.i(57400,"CarbonIcons","carbon_ui",!1)
F.cCm=new B.i(57409,"CarbonIcons","carbon_ui",!1)
F.a8f=new B.i(57414,"CarbonIcons","carbon_ui",!1)
F.cCp=new B.i(57418,"CarbonIcons","carbon_ui",!1)
F.az7=new B.i(57430,"CarbonIcons","carbon_ui",!1)
F.az8=new B.i(57433,"CarbonIcons","carbon_ui",!1)
F.cCs=new B.i(57434,"CarbonIcons","carbon_ui",!1)
F.cCv=new B.i(57448,"CarbonIcons","carbon_ui",!1)
F.cCw=new B.i(57450,"CarbonIcons","carbon_ui",!1)
F.cC1=new B.i(57352,"CarbonIcons","carbon_ui",!1)
F.dwb=new B.c1(F.cC1,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dwh=new B.c1(K.a8a,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dws=new B.c1(K.a8g,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dwB=new B.c1(K.Fm,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cC6=new B.i(57366,"CarbonIcons","carbon_ui",!1)
F.dwF=new B.c1(F.cC6,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.aAA=new B.c1(K.Fn,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dx2=new B.c1(F.az7,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dx3=new B.c1(F.az8,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cCc=new B.i(57393,"CarbonIcons","carbon_ui",!1)
F.dxf=new B.c1(F.cCc,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cCt=new B.i(57437,"CarbonIcons","carbon_ui",!1)
F.dxt=new B.c1(F.cCt,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dxH=new B.c1(K.az3,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cCn=new B.i(57411,"CarbonIcons","carbon_ui",!1)
F.cCu=new B.i(57438,"CarbonIcons","carbon_ui",!1)
F.dG6=x([F.cCn,F.a8f,K.Fn,F.cCu],B.L("o<i>"))
F.fdt=new A.dyc(Ae.kZ)
F.fdz=new A.GH(F.aAA,null)
F.dxg=new B.c1(F.a8f,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fdI=new A.GH(F.dxg,Ai.pw)
F.cCk=new B.i(57406,"CarbonIcons","carbon_ui",!1)
F.dwL=new B.c1(F.cCk,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fdJ=new A.GH(F.dwL,null)
F.fgd=new A.e3g(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"oNH","nJ1",()=>{var w,v,u=B.a([],B.L("o<dX>"))
for(w=$.mYj(),v=0;v<6;++v)u.push(w[v].d)
return u})
x($,"oKP","nHv",()=>{var w,v,u,t,s=B.a([],B.L("o<oD>"))
for(w=$.nJ1(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wy(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["PFxpW+Aozv2JxGk79bertOo0eqQ="]=a.current})($__dart_deferred_initializers__);