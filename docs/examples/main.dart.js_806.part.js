((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,V,G,T,A3,A4,D,O,A5,L,A6,P,W,A7,I,A8,A9,Q,Aa,Ab,Ac,A_,X,Ad,Ae,A0,R,Af,Ag,U,S,Ah,Ai,Aj,Ak,A1,N,H,Al,M,Am,An,Ao,Ap,Aq,A={
nOB(d){var x,w,v,u,t=null,s=Q.wf(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=B.d(new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
s=B.d(new D.e(s).aX(r),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aX(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.dS
break A}u=N.eS
break A}s=A.n7Y(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),x,t,u,s)
x=d.a.c.b.b
v=B.d(new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).aX(p),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return B.a([s,A.n7Y(t,t,v,B.d(new D.e(d.a.c.b.b).pZ(o),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,x)],y.z)},
ox7(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=B.d(new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=B.d(new D.e(w).pg(x.gpz(),t),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
x=A.n7Y(u,u,v,B.d(new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,x)
break A}return x},
nOg(d){var x=null,w="When you worked",v="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",u="Wann du gearbeitet hast",t=Q.wd(d.a.c),s=d.a.c,r=s.b.b,q=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u),p=new D.e(r).j(w,v,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",u)
r=new D.e(r).glb()
s=Q.we(s)
return B.h(B.a([E.Xj(B.d(q,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.afK(new E.bvL(t.c,t.a,t.b,p,0,60,r,s,x),x,x,x,x)],y.p),C.k,x,C.b,C.j,0,C.c)},
nNX(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){o=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.cP(m)
p.push(B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cO():m).b.r,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.cP(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.cO():m).b.r,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wb(n)
x=d.a.c
C.d.D(p,B.a([o,new E.bvW(n,m,new A.kfV(d),new D.e(x.b.b).glb(),Q.wc(x),e,w)],q))}p=B.h(p,C.k,w,C.b,C.j,12,C.c)
return B.h(B.a([E.Xj(B.d(r,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)),E.afK(p,w,w,w,w)],q),C.k,w,C.b,C.j,0,C.c)},
oAs(d){var x=null
return An.vH(B.J(x,x,x,B.tT(C.m,x,d.f,C.dZ,B.uL(),new A.llW(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.llX(d),y.H)},
oA2(d){return new A.lf5(d)},
nQ9(d){var x
d.e.fK(M.ds)
x=d.a.c
new A.lgy().$1(x.c)
x.W()},
oAe(d){var x,w,v,u,t,s,r,q,p,o=null,n="Search tasks",m="\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645",l="Aufgaben durchsuchen",k=d.a.c,j=k.c,i=k.gjo(),h=J.hg(d.a.c.z.a[3])&&j.gne()
k=d.a.c
x=k.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.aYG(B.a([E.Xk(E.xs(B.b6(F.aBi,o,o,o,o,o,o,o,o,o,o,o,o,o),k.gdU(),o,x,o),x),d.giC()],v),o,w)
t=new A.lhS()
w=d.a.c.b.b
x=new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l)
x=B.J(o,o,o,E.nsB(d.e,new D.e(w).j(n,m,"\u30bf\u30b9\u30af\u3092\u691c\u7d22",l),new A.ljg(d)),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,x,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o)
w=A.ozM(d)
k=j.gj_()
s=d.a
if(k===0)k=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{k=s.c.b.b
k=new D.e(k).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(k).dI(j.gj_())+")"}w=E.la(B.d(k,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,F.dDP,!1,o,w,!1)
k=d.a.c
s=k.e
r=B.b6(s?K.Ty:F.cIH,o,o,o,o,o,o,o,o,o,o,o,o,o)
k=k.b.b
k=B.a([x,A_.tr(w,o,o,8,E.la(B.d(s?new D.e(k).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(k).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,r,!1,o,new A.ljh(d),!1),8)],v)
if(j.gj_()>0){x=B.a([],v)
w=j.a
if(w!==L.fm)x.push(t.$2(new D.e(d.a.c.b.b).tk(w),new A.lji(d)))
for(w=j.d,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.c4(s),new A.ljj(d,s)))}for(w=j.e,w=w.gaN(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.cX(s),new A.ljk(d,s)))}k.push(A1.i3(x,M.av,8,8))}if(d.a.c.e)k.push(A.oyX(d))
x=d.a
if(h){w=B.b6(K.Tz,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
r=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
q=A.oA2(d)
p=E.a2B(B.a([E.la(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,!1,o,q,!1)],v),w,r,K.Ba,s)}else{w=B.b6(K.a9z,o,o,o,o,o,o,o,o,o,o,o,o,o)
x=x.c.b.b
s=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
p=E.a2B(C.aC,w,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),K.Ba,s)}x=d.a.c
if(x.y!==L.eq){k=B.aL(k,y.l)
k.push(d.jS(new A.ljl(p)))
return E.n7W(A.afN(B.h(k,C.k,o,C.b,C.j,16,C.c),o,o,!0,u),x.gdU())}k=B.aL(k,y.l)
w=i.length
if(w===0)k.push(p)
else k.push(E.Xj(B.d(new D.e(d.a.c.b.b).oj(w),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)))
return E.n7W(A.afN(Aq.t9(0,o,C.m,o,C.u,o,M.h6,o,o,o,!1,o,C.x,!1,B.a([new At.oc(B.h(k,C.k,o,C.b,C.j,16,C.c),o),Au.Jk(new A.ljm(i,d),i.length,o),Av.a0q],v)),o,o,!1,u),x.gdU())},
oyX(d){var x,w,v,u,t,s,r,q,p,o,n,m=null,l=y.N,k=A.nPF(d,T.fI(d.a.c.d,l)),j=d.a.c
j=B.J(m,m,m,E.eKs(m,B.d(new D.e(j.b.b).on(T.fI(j.d,l).a.a),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),K.Es,m),!1,m,m,m,m,m,!1,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)
x=d.a.c
w=y.p
x=H.bc(M.L,B.a([j,E.Kj(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),!1,m,x.gom(),!1)],w),M.ax,C.y,M.L,8,8,m)
j=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=k.length,t=y.v,s=0;s<k.length;k.length===u||(0,B.H)(k),++s){r=k[s]
q=r.a
p=r.c
p.toString
o=d.a.c
n=B.mA(l)
n.D(0,o.d)
v.push(new E.afW(q,new E.a2x(p,q,new T.lE(n,t).gaf(0)===0?m:r.b,m,m,m),m))}return B.h(B.a([x,E.nsK(v,j)],w),C.k,m,C.b,C.j,8,C.c)},
oz9(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cu([p],o),m=d.a.c
if(m.e)x=T.fI(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.Ht(new A.bXq(x,q),q):new A.aTg(o.cX(e.e),q)
m=d.a.c
w=B.d(D.aW(e.b,m.b.b),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.c4(e.d)
v=d.a.c.b.b
u=v===I.ao?"\u060c ":" \xb7 "
t=E.wt(new B.a6(!0,o,q),new A.l9B(d,e),x,B.d(m+u+new D.e(v).hI(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),w,q,q)
o=d.a.c
if(o.e)t=new B.cV(B.J(q,q,x,t,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=o.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
s=E.nsE(t,B.a([new E.Ni(m,new A.l9C(d,n,e),!1),new E.Ni(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.l9D(d,n),!0)],y.o))
if(d.a.c.e)r=s
else{if(x){o=d.c
o.toString
o=E.cP(o)
if(o==null)o=$.cO()
m=d.c
m.toString
m=E.nsv(o.a,E.q5(m)+1)
o=m}else o=C.E
r=new B.aA(o,!0,H.C(B.a([H.R(s,1),new B.n(Ak.mi,A.ozk(d,n,p),q)],y.p),C.h,q,C.b,C.j,0,q,q),q)}if(!f)return r
p=d.c
p.toString
p=E.cP(p)
return new B.ad(new B.ai(q,q,new B.c7(C.p,C.p,new B.at((p==null?$.cO():p).a.ch,1,C.O,-1),C.p),q,q,q,q,C.V),C.cM,r,q)},
nPF(d,e){var x,w,v,u,t=null,s=e.gf9(e)&&J.n9(d.a.c.z.a[3],new A.l8x(e)).cK(0,new A.l8y()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b6(s?F.cJ1:K.FT,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new E.zk(x,new A.l8z(d,e,s),u,!1),new E.zk(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.l8A(d,e),B.b6(F.cIN,t,t,t,t,t,t,t,t,t,t,t,t,t),!1),new E.zk(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.l8B(d,e),B.b6(K.aBk,t,t,t,t,t,t,t,t,t,t,t,t,t),!0)],y.Z)},
ozk(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===I.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.n7T(new A.l9X(t+s+f),A.nPF(d,e),u)},
bq1(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$bq1=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$bq1)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$bq1,w)},
nPY(d,e){return A.bq1(d,e,new A.lgj(d,e))},
ejw(d,e){var x=0,w=B.ar(y.H),v,u,t
var $async$ejw=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mb5(null,new A.lfM(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$ejw)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.bq1(d,e,new A.lfO(d,e,u)),$async$ejw)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$ejw,w)},
laE(d){return A.ozv(d)},
ozv(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$laE=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.mb5(new A.ldc(u,d),new A.lde(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$laE)
case 2:return B.ap(null,w)}})
return B.aq($async$laE,w)},
ozM(d){return new A.leM(d)},
oGp(d){return new G.a5(new A.m3U(d),null)},
mb5(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mc_(x,i))
return E.o4G(e,g,v==null?C.aC:v,w,i)}return E.csg(u,new A.mc0(d,h,e,f,i),g,i)},
lrg(d,e,f){var x,w,v,u,t=null,s=E.Xj(B.d(e,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)),r=y.p,q=B.a([],r)
for(x=G.a_(f,0,y.h),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
q.push(u.b.$1(u.a<f.length-1))}return B.h(B.a([s,E.eID(q,t,t)],r),C.k,t,C.b,C.j,0,C.c)},
oBr(d){var x,w,v,u,t,s=null,r="Zeiterfassung",q=d.a.c,p=q.w,o=new D.e(q.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),n=B.a([],y.A)
for(x=y.D,w=0;w<2;++w){v=Aa.eM[w]
u=new D.e(d.a.c.b.b)
n.push(new E.ug(v,[u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],x))}t=E.n80(q.gVa(),o,n,p,y.aG)
q=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",r),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
q=E.aYG(B.a([d.giC()],y.p),s,q)
return A.afN(d.jS(new A.lxR(t,d,p)),s,1136,!0,q)},
nQD(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qg(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Xk(E.xs(B.b6(K.a9A,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lrN(d),v,x,v),x)
w=H.R(B.J(v,v,v,new B.a6(!0,new G.a5(new A.lrP(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return H.C(B.a([x,w,E.Xk(E.xs(B.b6(K.a9B,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.lrQ(d),v,u,v),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
oAQ(a8,a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=a8.c
a7.toString
a7=E.cP(a7)
if(a7==null)a7=$.cO()
x=a8.c
x.toString
x=E.cP(x)
w=(x==null?$.cO():x).a
x=a8.a.c
v=x.Q
u=x.ml(v)
x=a8.c
x.toString
x=B.S(x,C.z)
x=x==null?a6:x.gS()
t=(x==null?C.w:x).Z(1)>=1.6
if(u.length===0)return E.a2B(C.aC,F.aCK,a6,K.Ba,B.d(new D.e(a8.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))
x=a8.a.c.pt(v,a9)
s=y.p
r=B.a([],s)
for(q=a8.a.c.nj(v),p=q.length,a7=a7.b.x,o=w.cP,n=y.R,m=w.cW,l=0;l<q.length;q.length===p||(0,B.H)(q),++l){k=q[l]
j=new D.e(a8.a.c.b.b).ni(k)
if(t)i="\n"
else i=a8.a.c.b.b===I.ao?"\u060c ":" \xb7 "
h=a8.a.c
h=new D.e(h.b.b).aX(h.hq(v)[B.b5(k)-1])
i=B.a([new B.bQ(i+h,a6,a6,C.a2,a6,a6,a6,a6,a6,a6,new B.aD(!0,m,a6,a6,a6,a6,a6,C.aF,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6))],n)
h=B.a([],s)
for(g=C.d.gaN(u),f=new B.mc(g,new A.lr1(k));f.B();){e=g.gF().a
d=e[4]
a0=a8.a.c.b.b
a1=D.aW(e[3],a0)
a0=new D.e(a0).fO(e[5])
a2=new D.e(a8.a.c.b.b).fO(e[1])
a3=a8.a.c
a4=a3.b.b===I.ao?"\u060c ":" \xb7 "
a3=a3.c4(e[4])
a5=t?"\n"+new D.e(a8.a.c.b.b).aX(e[1]-e[5]):""
e=t?a6:new B.N(new D.e(a8.a.c.b.b).aX(e[1]-e[5]),a6,a7.cD(o,V.a5),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6)
h.push(new E.Nh(new B.N(a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new B.N(a0+"\u2013"+a2+a4+a3+a5,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),new A.Ht(new A.bmp(d,a6),a6),e,a6,a6,!1,a6))}r.push(new E.a2v(new B.N(a6,new B.bQ(j,i,a6,C.a2,a6,a6,a6,a6,a6,a6,a6),a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6),B.h(h,C.k,a6,C.b,C.j,0,C.c),!1,a6,k,a6))}return E.nse(r,x,K.eRC,!0,new A.lr2(a8,v))},
oBJ(d,a0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="Hours logged",i="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",h="\u8a18\u9332\u3057\u305f\u6642\u9593",g="Erfasste Stunden",f=y.k,e=J.kz(7,f)
for(x=0;x<7;++x)e[x]=B.U(B.an(a0),B.aw(a0),B.aG(a0)+x,0,0,0,0)
w=d.a.c.hq(a0)
v=y.s
u=B.a([],v)
for(f=G.a_(e,0,f),t=J.P(f.a),f=f.b,s=new G.a0(t,f);s.B();){r=s.c
r=r>=0?new B.v(f+r,t.gF()):B.M(B.Z())
q=d.a.c.b.b
u.push(new D.e(q).gcr()[B.b5(r.b)-1]+" "+new D.e(q).aX(w[r.a]))}f=d.c
f.toString
f=B.S(f,C.z)
f=f==null?k:f.gS()
f=(f==null?C.w:f).Z(12)
t=d.a.c.b.b
s=new D.e(t).j(j,i,h,g)
t=C.d.aC(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=e[p]
u=d.a.c.b.b
v.push(u===I.ao?I.cd[B.b5(o)-1]:new D.e(u).gcr()[B.b5(o)-1])}u=new D.e(d.a.c.b.b).j(j,i,h,g)
r=B.a([],y.e)
for(q=G.a_(w,0,y.S),n=J.P(q.a),q=q.b,m=new G.a0(n,q);m.B();){l=m.c
l=l>=0?new B.v(q+l,n.gF()):B.M(B.Z())
r.push(new R.cG(l.a,l.b/60))}u=B.a([new R.de(u,r)],y.c)
r=new D.e(d.a.c.b.b).j(j,i,h,g)
return B.J(k,k,k,new B.a6(!0,E.nsg(v,180*C.i.G(f/12,1,1.6),r,u),k),!1,k,k,k,k,k,!1,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,s,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,t)},
ls1(d){var x=0,w=B.ar(y.H),v,u,t
var $async$ls1=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:u=new B.al(null,y.g)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.mb5(new A.lsD(u,d),new A.lsE(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$ls1)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.n02(t,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$ls1,w)},
nQE(d){return new A.lsZ(d)},
oB7(d){return new A.lth(d)},
lwR(d){var x=0,w=B.ar(y.H),v
var $async$lwR=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.csg(null,new A.lxn(d),v,y.y),$async$lwR)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fe(I.bj)}return B.ap(null,w)}})
return B.aq($async$lwR,w)},
lpW(d,e,f,g,h,i,j){return new A.lqI(e,f,i,d,h,g,j)},
oBd(d){var x,w,v,u,t,s,r,q,p,o,n=null,m="Weekly target",l="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",k="Wochenziel",j=d.a.c.b,i=d.c
i.toString
i=E.cP(i)
if(i==null)i=$.cO()
x=y.Y
w=A.lrg(d,new D.e(d.a.c.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),B.a([new A.luM(d),new A.luN(d,i.a.e8)],x))
i=d.a.c.b.b
v=new D.e(i).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
u=A.lpW(d,new D.e(i).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(i).gD5(),new A.luP(j),L.ix,j.a,y.Q)
t=new D.e(i).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
s=j.d
if(s==null)s=0
r=A.lrg(d,v,B.a([u,A.lpW(d,t,new A.luQ(d),new A.luR(j),Aw.xr,s,y.i),A.lpW(d,new D.e(i).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.luS(),new A.luT(j),I.i9,j.b,y.aa),A.lpW(d,new D.e(i).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6","Anzeigedichte"),new A.luU(d),new A.luV(j),Ax.GU,j.c,y.y)],x))
i=d.a.c.b.b
s=E.Xj(B.d(new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n))
t=j.e
u=y.p
q=B.h(B.a([s,E.nsA(new A.luW(d),5,60,5,new A.luX(j),new D.e(i).j(m,l,"\u9031\u306e\u76ee\u6a19\u6642\u9593",k),t/60)],u),C.k,n,C.b,C.j,0,C.c)
t=new A.lwG(P.et())
p=A.lrg(d,new D.e(d.a.c.b.b).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),B.a([new A.luY(d,t),new A.lv_(d,t)],x))
o=A.lrg(d,new D.e(d.a.c.b.b).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),B.a([new A.lv0(d)],x))
x=B.d(new D.e(d.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n)
return A.afN(new G.a5(new A.lv1(w,q,o,r,p,d),n),n,1136,!0,E.aYG(B.a([d.giC()],u),n,x))},
oH_(d,e,f){return E.n83(d,new A.m4r(f),new R.ew(C.q.cs(e,60),C.q.a5(e,60),0))},
ni6(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gS()
if((x==null?C.w:x).Z(1)>=1.5)x="\n"
else x=d.a.c.b.b===I.ao?"\u060c ":" \xb7 "
return x},
ell(d,e){var x=d.a
return e<10?new D.e(x.c.b.b).dI(0)+new D.e(d.a.c.b.b).dI(e):new D.e(x.c.b.b).dI(e)},
oEg(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.aYG(B.a([E.Xk(E.xs(B.b6(F.cIO,x,x,x,x,x,x,x,x,x,x,x,x,x),d.giq(),x,w,x),w),new G.cp(d.giC(),d.z)],y.p),x,v)
return A.afN(d.jS(new A.lO3(d)),x,1136,!0,v)},
oCP(d,e,f,g){var x=null,w=new A.lF7()
return B.h(B.a([w.$2(E.Xj(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),E.Xj(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))),w.$3$level(B.iy(e.xl(),d.x,x,x),f.xl(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
oDq(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jk("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj7()
v=B.aN(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lHe(j),v),v.l("b7.E"))
w=d.c
w.toString
w=E.cP(w)
t=(w==null?$.cO():w).a
w=d.c
w.toString
w=E.cP(w)
s=(w==null?$.cO():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gS()
q=(w==null?C.w:w).Z(1)
w=new A.lGA(d,j,s,x,t)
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
p=E.eKs(Ae.m8,p,K.Pd,x?K.akC:K.akD)
o=o.b
if(x){v.toString
v=o.b
v=D.aW(i.b,v)}else{v.toString
v=new D.e(o.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")}o=x?t.cP:t.cW
m=y.p
o=B.a([new B.a7(C.F,l,l,p,l),B.d(v,L.jh,l,l,l,l,l,l,l,l,s.ch.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.c4(i.d)+A.ni6(d)+new D.e(d.a.c.b.b).oo(j.a),l,l,l,l,l,l,l,l,l,s.r.u(t.cW),l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===I.ld&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).l5(r,v.cX(r.a[3])),l,l,l,l,l,l,l,l,l,s.r.u(t.cW),l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.r.u(t.cW),l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jw(C.eJ)
k=O.lm(new A.lHf(w),d.a.c.a.e.$0(),k,y.k)}return new G.a5(new A.lHg(d,u,new A.lHq(x,d,q,u),x,E.afK(B.h(B.a([v,k],m),C.k,l,C.cU,C.j,8,C.c),Ad.lc,l,l,l)),L.iN)},
oDO(d){var x=$.dn(),w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
return new G.a5(new A.lJT(d,d.a.c.jc(w),d.a.c.hq(w)),null)},
oD2(d,e,f){var x,w,v,u,t,s,r=null,q=d.a.c,p=q.z.a[4]
p=p==null?r:p.b
x=e.a
w=q.c4(e.d)
q=d.a.c.b.b
v=y.O
u=e.y
t=B.d(D.aW(e.b,q),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
s=B.d(w,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
q=p===x?B.J(r,r,r,F.fpY,!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,new D.e(q).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r):r
return new B.cV(B.J(r,r,u,E.wt(new B.a6(!0,new A.Ht(new A.bXq(u,r),new G.ax("today-plan-lead-"+x,v)),r),new A.lFv(d,e),!1,s,t,q,r),!1,r,r,r,r,r,!1,r,!1,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,C.o,r),new G.ax("plan-"+x,v))},
mYV(d){var x=0,w=B.ar(y.l),v
var $async$mYV=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o__(),$async$mYV)
case 3:v=new A.bRj(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYV,w)},
nkB(d){return A4.zH(new A.mcE(d),C.ac,null,C.ac,y.H)},
c_S:function c_S(d,e,f){this.c=d
this.d=e
this.a=f},
c09:function c09(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEK:function iEK(d){this.a=d},
iEL:function iEL(d){this.a=d},
iFi:function iFi(d){this.a=d},
iFk:function iFk(d){this.a=d},
iKi:function iKi(d){this.a=d},
iJW:function iJW(d,e){this.a=d
this.b=e},
iK8:function iK8(){},
iHR:function iHR(d){this.a=d},
iHG:function iHG(d,e){this.a=d
this.b=e},
iHH:function iHH(d,e){this.a=d
this.b=e},
iHL:function iHL(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
iFR:function iFR(d,e){this.a=d
this.b=e},
iFS:function iFS(d,e){this.a=d
this.b=e},
iHI:function iHI(d,e){this.a=d
this.b=e},
iHJ:function iHJ(d,e){this.a=d
this.b=e},
iHK:function iHK(d,e){this.a=d
this.b=e},
iHM:function iHM(d,e){this.a=d
this.b=e},
iHN:function iHN(d,e){this.a=d
this.b=e},
iHO:function iHO(d){this.a=d},
kfV:function kfV(d){this.a=d},
llX:function llX(d){this.a=d},
llW:function llW(d){this.a=d},
llt:function llt(d){this.a=d},
lle:function lle(d){this.a=d},
ll0:function ll0(d){this.a=d},
lkD:function lkD(d){this.a=d},
lkC:function lkC(d,e){this.a=d
this.b=e},
lkA:function lkA(){},
lkz:function lkz(d,e){this.a=d
this.b=e},
ljK:function ljK(d,e){this.a=d
this.b=e},
lkB:function lkB(d){this.a=d},
lf5:function lf5(d){this.a=d},
lgy:function lgy(){},
lhS:function lhS(){},
lhX:function lhX(d){this.a=d},
ljg:function ljg(d){this.a=d},
lhG:function lhG(d){this.a=d},
ljh:function ljh(d){this.a=d},
lji:function lji(d){this.a=d},
lhF:function lhF(){},
ljj:function ljj(d,e){this.a=d
this.b=e},
lhE:function lhE(d){this.a=d},
ljk:function ljk(d,e){this.a=d
this.b=e},
lhD:function lhD(d){this.a=d},
ljl:function ljl(d){this.a=d},
ljm:function ljm(d,e){this.a=d
this.b=e},
l9B:function l9B(d,e){this.a=d
this.b=e},
l9C:function l9C(d,e,f){this.a=d
this.b=e
this.c=f},
l97:function l97(d,e,f){this.a=d
this.b=e
this.c=f},
l9D:function l9D(d,e){this.a=d
this.b=e},
l8x:function l8x(d){this.a=d},
l8y:function l8y(){},
l8z:function l8z(d,e,f){this.a=d
this.b=e
this.c=f},
l83:function l83(d,e,f){this.a=d
this.b=e
this.c=f},
l8A:function l8A(d,e){this.a=d
this.b=e},
l8B:function l8B(d,e){this.a=d
this.b=e},
l9X:function l9X(d){this.a=d},
lgj:function lgj(d,e){this.a=d
this.b=e},
lg7:function lg7(d,e){this.a=d
this.b=e},
lfM:function lfM(d){this.a=d},
lfz:function lfz(d,e){this.a=d
this.b=e},
lfO:function lfO(d,e,f){this.a=d
this.b=e
this.c=f},
leM:function leM(d){this.a=d},
lde:function lde(d,e){this.a=d
this.b=e},
lcR:function lcR(d,e){this.a=d
this.b=e},
lcm:function lcm(d,e,f){this.a=d
this.b=e
this.c=f},
lbN:function lbN(d,e){this.a=d
this.b=e},
lb3:function lb3(d,e){this.a=d
this.b=e},
lbO:function lbO(d,e){this.a=d
this.b=e},
lb1:function lb1(d,e){this.a=d
this.b=e},
lbP:function lbP(d,e){this.a=d
this.b=e},
lb0:function lb0(d,e){this.a=d
this.b=e},
lbQ:function lbQ(d,e){this.a=d
this.b=e},
lb_:function lb_(d,e){this.a=d
this.b=e},
ldc:function ldc(d,e){this.a=d
this.b=e},
lcT:function lcT(d,e){this.a=d
this.b=e},
lcU:function lcU(d,e,f){this.a=d
this.b=e
this.c=f},
lcn:function lcn(d){this.a=d},
m3U:function m3U(d){this.a=d},
mc_:function mc_(d,e){this.a=d
this.b=e},
mc0:function mc0(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mbu:function mbu(d,e){this.a=d
this.b=e},
mbv:function mbv(d){this.a=d},
lxR:function lxR(d,e,f){this.a=d
this.b=e
this.c=f},
lxw:function lxw(d,e,f){this.a=d
this.b=e
this.c=f},
lrN:function lrN(d){this.a=d},
lrP:function lrP(d,e){this.a=d
this.b=e},
lrQ:function lrQ(d){this.a=d},
lr2:function lr2(d,e){this.a=d
this.b=e},
lr1:function lr1(d){this.a=d},
lsZ:function lsZ(d){this.a=d},
lsE:function lsE(d,e){this.a=d
this.b=e},
lsD:function lsD(d,e){this.a=d
this.b=e},
lsd:function lsd(d,e){this.a=d
this.b=e},
lth:function lth(d){this.a=d},
lxn:function lxn(d){this.a=d},
lx3:function lx3(d){this.a=d},
lx5:function lx5(d){this.a=d},
lqI:function lqI(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lqr:function lqr(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lqd:function lqd(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
lq2:function lq2(d,e){this.a=d
this.b=e},
lqc:function lqc(d,e,f){this.a=d
this.b=e
this.c=f},
lq3:function lq3(d,e){this.a=d
this.b=e},
luM:function luM(d){this.a=d},
luN:function luN(d,e){this.a=d
this.b=e},
luP:function luP(d){this.a=d},
lul:function lul(d,e){this.a=d
this.b=e},
luQ:function luQ(d){this.a=d},
luR:function luR(d){this.a=d},
luk:function luk(d,e){this.a=d
this.b=e},
luS:function luS(){},
luT:function luT(d){this.a=d},
luj:function luj(d,e){this.a=d
this.b=e},
luU:function luU(d){this.a=d},
luV:function luV(d){this.a=d},
lui:function lui(d,e){this.a=d
this.b=e},
luW:function luW(d){this.a=d},
luX:function luX(d){this.a=d},
luh:function luh(d,e){this.a=d
this.b=e},
lwG:function lwG(d){this.a=d},
luY:function luY(d,e){this.a=d
this.b=e},
lv_:function lv_(d,e){this.a=d
this.b=e},
lv0:function lv0(d){this.a=d},
lv1:function lv1(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aVn:function aVn(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c9o:function c9o(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jGm:function jGm(d){this.a=d},
jGd:function jGd(d,e){this.a=d
this.b=e},
aU5:function aU5(d,e){this.c=d
this.a=e},
c0C:function c0C(){this.d=$
this.c=this.a=null},
iNh:function iNh(d){this.a=d},
iMY:function iMY(d){this.a=d},
iMu:function iMu(d,e){this.a=d
this.b=e},
iN_:function iN_(d){this.a=d},
iMt:function iMt(d,e){this.a=d
this.b=e},
iN0:function iN0(d){this.a=d},
iMr:function iMr(d,e){this.a=d
this.b=e},
m4r:function m4r(d){this.a=d},
lO3:function lO3(d){this.a=d},
lN4:function lN4(d){this.a=d},
lMv:function lMv(d){this.a=d},
lMw:function lMw(d,e){this.a=d
this.b=e},
lMx:function lMx(d,e){this.a=d
this.b=e},
lL4:function lL4(){},
lL5:function lL5(d){this.a=d},
lMy:function lMy(d){this.a=d},
lMz:function lMz(d,e){this.a=d
this.b=e},
lMA:function lMA(d){this.a=d},
lL3:function lL3(d){this.a=d},
lMB:function lMB(d){this.a=d},
lMC:function lMC(d,e){this.a=d
this.b=e},
lL2:function lL2(d,e){this.a=d
this.b=e},
lMD:function lMD(d,e){this.a=d
this.b=e},
lMF:function lMF(d,e,f){this.a=d
this.b=e
this.c=f},
lL0:function lL0(d){this.a=d},
lL1:function lL1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lNo:function lNo(){},
lF7:function lF7(){},
lHe:function lHe(d){this.a=d},
lHq:function lHq(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lI1:function lI1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHQ:function lHQ(d){this.a=d},
lHR:function lHR(d,e){this.a=d
this.b=e},
lGA:function lGA(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lHf:function lHf(d){this.a=d},
lHg:function lHg(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lJT:function lJT(d,e,f){this.a=d
this.b=e
this.c=f},
lJJ:function lJJ(d){this.a=d},
lJB:function lJB(d){this.a=d},
lFv:function lFv(d,e){this.a=d
this.b=e},
Ht:function Ht(d,e){this.c=d
this.a=e},
bmp:function bmp(d,e){this.c=d
this.a=e},
jNa:function jNa(d){this.a=d},
dHf:function dHf(d){this.a=d},
bXq:function bXq(d,e){this.c=d
this.a=e},
chV:function chV(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
VQ:function VQ(d,e,f){this.c=d
this.e=e
this.a=f},
eoZ:function eoZ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lV3:function lV3(){},
drB:function drB(d,e,f){this.c=d
this.d=e
this.a=f},
ixr:function ixr(d,e){this.a=d
this.b=e},
brz:function brz(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_Q:function m_Q(){},
m_y:function m_y(d){this.a=d},
m_d:function m_d(d){this.a=d},
m_e:function m_e(d){this.a=d},
m_f:function m_f(d){this.a=d},
m0w:function m0w(d,e){this.a=d
this.b=e},
lZ9:function lZ9(d){this.a=d},
lYS:function lYS(d){this.a=d},
lYU:function lYU(d){this.a=d},
lYT:function lYT(d){this.a=d},
ee3:function ee3(d){this.a=d},
aTg:function aTg(d,e){this.d=d
this.a=e},
dwD:function dwD(d,e){this.c=d
this.a=e},
bRj:function bRj(d,e){this.c=d
this.a=e},
edL:function edL(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
kNE:function kNE(d){this.a=d},
kNF:function kNF(d){this.a=d},
kNG:function kNG(d){this.a=d},
kNC:function kNC(d){this.a=d},
kND:function kND(d){this.a=d},
kNB:function kNB(d,e){this.a=d
this.b=e},
kNA:function kNA(d){this.a=d},
kNz:function kNz(d){this.a=d},
mcE:function mcE(d){this.a=d},
cmv:function cmv(d,e){this.c=d
this.a=e},
nsq(d){return new E.bvN(d,null)},
n7Y(d,e,f,g,h,i){return new E.R6(i,f,g,d,h,!0,e,null,null,null)},
afN(d,e,f,g,h){return new E.R5(d,h,e,g,f,null)}},F,E,K,Ar,Y,A2,Z,As,At,Au,Av,Aw,Ax,Ay,Az
J=c[1]
B=c[0]
C=c[2]
V=c[371]
G=c[361]
T=c[360]
A3=c[456]
A4=c[354]
D=c[245]
O=c[240]
A5=c[185]
L=c[989]
A6=c[325]
P=c[192]
W=c[279]
A7=c[221]
I=c[986]
A8=c[562]
A9=c[352]
Q=c[220]
Aa=c[992]
Ab=c[284]
Ac=c[355]
A_=c[178]
X=c[210]
Ad=c[1021]
Ae=c[1019]
A0=c[1020]
R=c[347]
Af=c[997]
Ag=c[171]
U=c[329]
S=c[372]
Ah=c[995]
Ai=c[1042]
Aj=c[254]
Ak=c[624]
A1=c[308]
N=c[364]
H=c[359]
Al=c[209]
M=c[381]
Am=c[275]
An=c[236]
Ao=c[228]
Ap=c[201]
Aq=c[319]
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
A.c_S.prototype={
p(){return new A.c09()}}
A.c09.prototype={
ged(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.b,w)
v=this.d=new H.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
giQ(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aW(x.as.b.c,w)
v=this.e=new H.cD(new B.dE(w,C.cK,C.bF),$.a4())}return v},
m(){var x=this.ged(),w=$.a4()
x.k1$=w
x.id$=0
x=this.giQ()
x.k1$=w
x.id$=0
this.R()},
ciu(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jG(u.d).length===0)return E.a2B(C.aC,F.dCR,v,K.Ba,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
u=w.c
u.toString
x=E.cP(u)
if(x==null)x=$.cO()
u=w.a
return new O.qK(u.c.a.c,u.d,new A.iEK(x),new A.iEL(w),L.lu,v)},
civ(){return new Al.t8(new A.iFi(this),new A.iFk(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bw(new A.iKi(this),null,this.a.c.a.c,null)}}
A.aVn.prototype={
p(){return new A.c9o(this.$ti.l("c9o<1>"))}}
A.c9o.prototype={
h(d){var x=this,w=x.a,v=w.c,u=w.d,t=x.d
if(t===$)t=x.d=w.f
return B.h(B.a([E.nsz(t,w.e,new A.jGm(x),u,v,x.$ti.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aU5.prototype={
p(){return new A.c0C()}}
A.c0C.prototype={
gc0(){var x,w,v,u=this,t=u.d
if(t===$){x=u.a.c.Q
w=$.dn()
v=O.uj(x.i(0,B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0))?w:u.a.c.Q)
u.d!==$&&B.aK()
u.d=v
t=v}return t},
m(){var x=this.gc0()
x.k1$=$.a4()
x.id$=0
this.R()},
h(d){return new B.bw(new A.iNh(this),null,this.gc0(),null)}}
A.Ht.prototype={
h(d){return B.b9(B.Q(B.bs(this.c,Ar.Le),null,null),24,null)}}
A.bmp.prototype={
h(d){var x,w,v=E.cP(d)
if(v==null)v=$.cO()
x=C.d.ei(I.bh,new A.jNa(this))
w=x<0?0:x
return B.b9(new B.aA(E.bsl(v.a,w),!0,null,null),12,null)}}
A.dHf.prototype={
h(d){var x=null,w=E.cP(d)
if(w==null)w=$.cO()
return B.b9(new B.ad(new H.bl(w.a.cj,x,x,x,new B.lJ(0,C.p)),C.S,x,x),10,x)}}
A.bXq.prototype={
h(d){var x,w,v=null,u=E.cP(d),t=(u==null?$.cO():u).a
u=this.c
x=u?t.ry:v
w=u?v:Ab.e3(t.ry,-1,C.O,1)
u=u?new E.bvE(!0,t.R8,v,v):v
return B.b9(new B.ad(new B.ai(x,v,w,C.yn,v,v,v,C.V),C.S,u,v),16,v)}}
A.chV.prototype={
h(d){var x,w,v,u,t,s=this,r=null,q=E.cP(d)
if(q==null)q=$.cO()
x=q.b
w=s.d
v=s.e
u=q.a.cW
t=y.p
return E.afK(new B.a6(!0,B.h(B.a([H.C(B.a([B.b6(s.c,r,r,u,r,r,r,r,r,r,r,16,r,r),new H.au(1,C.R,B.d(w,r,r,r,r,r,r,r,r,r,x.a.u(u),r,r,r,r,r),r)],t),C.h,r,C.b,C.j,8,r,r),B.d(v,r,r,r,r,r,r,r,r,r,x.CW.d5(V.a5),r,r,r,r,r)],t),C.v,r,C.b,C.j,4,C.c),r),r,s.f,w+", "+v,r)}}
A.VQ.prototype={
xm(d){var x,w,v,u,t,s=d?this.a:null,r=B.a([],y.p)
for(x=this.e,w=G.a_(x,0,y.h),v=J.P(w.a),w=w.b,u=new G.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Z())
r.push(t.b.$1(t.a<x.length-1))}return E.eID(r,null,s)},
xl(){return this.xm(!0)},
h(d){var x=null
return B.h(B.a([E.Xj(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),this.xm(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.eoZ.prototype={
h(a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=null,a7=E.cP(a8)
if(a7==null)a7=$.cO()
x=a7.a
w=$.dn()
v=B.U(B.an(w),B.aw(w),B.aG(w)+(1-B.b5(w)),0,0,0,0)
u=this.d
t=C.q.cs(C.d.aM(u,480,new A.lV3())+479,480)*480
s=this.c
r=a7.b.a
q=x.cW
p=B.d(s.aX(t),a6,a6,a6,a6,a6,a6,a6,a6,a6,r.u(q),a6,a6,a6,a6,a6)
o=y.p
n=B.a([],o)
for(u=G.a_(u,0,y.S),m=J.P(u.a),u=u.b,l=new G.a0(m,u),k=y.O,j=this.e,i=x.cP,h=s.a===I.ao,g=w.a,f=w.b,w=w.c;l.B();){e=l.c
e=e>=0?new B.v(u+e,m.gF()):B.M(B.Z())
d=e.a
a0=e.b
e=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
e=s.gcr()[B.b5(e)-1]
a1=s.aX(a0)
a2=""+d
a3=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a3=a3.a===g&&a3.b===f&&a3.c===w
if(j){a4=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a4=(h?I.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1])[0]}else{a4=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a4=h?I.cd[B.b5(a4)-1]:s.gcr()[B.b5(a4)-1]}a5=B.U(B.an(v),B.aw(v),B.aG(v)+d,0,0,0,0)
a2=B.h(B.a([new H.bn(1,C.a8,new A.drB(a0/t,a3,new G.ax("today-day-slot-"+a2,k)),a6),new B.N(a4,a6,r.yz(a5.a===g&&a5.b===f&&a5.c===w?i:q,0),a6,a6,a6,a6,a6,a6,a6,1,a6,a6,a6,a6,a6,new G.ax("today-day-label-"+a2,k))],o),C.h,a6,C.b,C.j,8,C.c)
n.push(new H.bn(1,C.a8,new B.di(new B.fZ(a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,e+", "+a1,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,a6,C.o,a6,a6,a6,a6),!1,!1,a6,!0,!1,a2,a6),a6))}return E.afK(B.h(B.a([p,H.R(H.C(n,C.k,Y.AJ,C.b,C.j,0,a6,a6),1)],o),C.k,a6,C.b,C.j,4,C.c),L.iO,a6,a6,a6)}}
A.drB.prototype={
h(d){var x=E.cP(d)
return new G.a5(new A.ixr(this,(x==null?$.cO():x).a),null)}}
A.brz.prototype={
gfi(){var x=this.d
return x===$?this.d=A5.zK(new A.m_Q()):x},
m(){var x=this.e
x.k1$=$.a4()
x.id$=0
this.R()},
cG(){var x=0,w=B.ar(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$cG=B.as(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:p=r.a.c.as
if((p==null?null:p.ghU())!==!0){v=!0
x=1
break}if(r.r){v=!1
x=1
break}r.r=!0
u=3
p=r.c
p.toString
x=6
return B.ae(E.csg(null,new A.m_y(r),p,y.y),$async$cG)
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
bv(d){return this.bmx(d)},
bmx(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cH9(d)},
cH9(d){var x=0,w=B.ar(y.H),v=this,u,t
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
hl(){var x=this,w=x.a.c,v=!1
if(w.f)if(!x.r)if(w.r===I.d7){w=w.as
w=(w==null?null:w.ghU())===!0&&x.a.c.jz()}else w=v
else w=v
else w=v
if(w){A7.wr()
w=x.gfi()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.n02(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(I.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===I.bj){u=v.a.c
u.fe(I.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i6(){var x,w,v,u,t,s,r,q=this,p=q.a.c
if(!p.f||q.r||p.CW!=null)return
x=q.c
x.toString
p=new D.e(p.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.K)
for(v=0;v<4;++v){u=I.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new E.Kk([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],new A.m0w(q,u),null,C.ap))}w.push(new E.Kk(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.nQE(q),null,C.ap))
w.push(new E.Kk(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),q.giq(),null,C.ap))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=P.et()
w.push(new E.Kk(t,q.gia(),W.ie(s,new B.cH(C.cT,!P.et(),!1,!1,r,C.aO),!0),C.ap))}E.o4H(x,w,p)},
giC(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.aa,y.w).w
x=u.gkT()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Xk(E.xs(B.b6(K.Tz,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,r,t),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.et()
v=r+"  "+W.ie(w,new B.cH(C.f9,!P.et(),!1,!1,v,C.aO),!0)
v=E.Xk(E.xs(B.b6(F.cIW,t,t,t,t,t,t,t,t,t,t,t,t,t),x,t,v,t),v)
r=v}return r},
jS(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a2B(B.a([E.la(B.d(R.T(v).ghR(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dDD,!1,t,s.gdU(),!1)],y.p),t,x,K.Pc,w)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(F.bkH)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bw(new A.lZ9(this),null,this.a.c,null)}}
A.ee3.prototype={
h(d){var x,w=null,v=E.cP(d)
if(v==null)v=$.cO()
x=v.a
return B.J(w,w,w,H.C(B.a([B.b9(new B.aA(x.x1,!0,B.Q(B.b6(F.cJ5,w,w,x.RG,w,w,w,w,w,w,w,20,w,w),w,w),w),32,w),new H.au(1,C.R,B.d("Stint",w,w,w,w,w,w,w,w,w,v.b.at,w,w,w,w,w),w)],y.p),C.h,w,C.b,C.j,12,w,w),!1,w,w,w,w,w,!0,w,!1,w,w,!0,w,w,w,w,w,w,w,w,w,w,"Stint",w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,w)}}
A.aTg.prototype={
h(d){var x=null
return new B.a6(!0,new E.Xe(this.d,x,36,x,x),x)}}
A.dwD.prototype={
h(d){var x=null,w=E.cP(d)
if(w==null)w=$.cO()
return B.J(x,x,x,new B.n(A8.ei,B.d(this.c,x,x,x,x,x,x,x,x,x,w.b.r.u(w.a.e8),x,x,x,x,x),x),!1,x,x,x,x,x,!1,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.bRj.prototype={
p(){return new A.edL(new B.al(null,y.t))}}
A.edL.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=O.uz(x,v.a.c,$.oaD())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bw(new A.kNE(this),null,this.gfz().b,null)}}
A.cmv.prototype={
p(){var x=null,w=y.J
return new A.brz(new H.cD(M.bw,$.a4()),new B.al(x,y.r),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
var z=a.updateTypes(["Nh(A)","~(k0)","A(ha)","R3(c)","~()","eI(c,D)","a5()","~(ew?)","bX<~>()","aYV()","R5(c)","afM(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","b8(c,cD,~()?)","cp(c,x)","ka<a8?>(c,b?)","afW(c,~(),A)","aYR(c)","fg(c)","~(el)","~(ek)","hv(c,D)","a5(c,b?)","ho(c,b?)","aU5(c)","kb<l>(c,D)","~(eS)","l(ef)","~(ef)","l(r,ff)","VQ(c,iF<aX>)","Xi<~>(b(c))","a2D(b)","afJ(c,b?)","R7(dC)","~(Y<en>)"])
A.iEK.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.a.u(w.a.cW),C.a1,x,x,x,x)},
$S:59}
A.iEL.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?N.cf:N.f_
x=v.cX(x)
v=t[0]
return E.oeg(null,e.c,x,w,t[3],u,v)},
$S:z+11}
A.iFi.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iFk.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c.a.c.b.b
return H.C(B.a([H.R(E.a2C(x,!1,e,!0,x,x,x,x,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(t).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.xs(F.dE2,f,x,new D.e(t).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),x)],y.p),C.cl,x,C.b,C.j,8,x,x)},
$S:z+12}
A.iKi.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bw(new A.iJW(x,v),null,v,null)},
$S:12}
A.iJW.prototype={
$2(b5,b6){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=null,d="Task details",a0="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",a1="Estimate (minutes)",a2="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",a3="Sch\xe4tzung (Minuten)",a4="Priority",a5="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a6="Priorit\xe4t",a7=this.a,a8=this.b,a9=a7.a.c.a.c.jG(a8.b.a),b0=a7.a.c.a.c,b1=b0.x===I.h8,b2=a8.b,b3=a8.c?a8.jl(new D.e(b0.b.b)):C.dE,b4=new A.iK8()
b0=a7.a
x=b0.c
w=E.aYG(C.aC,a7.giw(),B.d(new D.e(x.a.c.b.b).j(d,a0,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e))
if(b1){x=a7.civ()
v=x
x=b0
b0=v}else{b0=x.c
b0.toString
x=P.et()
x=W.ie(b0,new B.cH(C.cT,!P.et(),!1,!1,x,C.aO),!0)
b0=a8.ghU()?a7.a.c.gia():e
u=a7.a
x=E.Xk(E.Ec(!1,B.d(new D.e(u.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),F.dDa,!1,e,b0,!1),x)
b0=x
x=u}x=x.c.a.c
u=x.b.b
t=new D.e(u).j(d,a0,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
s=x.x
r=y.B
q=y.p
s=B.a([E.n80(x.gV9(),t,B.a([new E.ug(I.y0,new D.e(u).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),r),new E.ug(I.h8,new D.e(u).pJ(a9.length),r)],y.V),s,y.m)],q)
if(b1)s.push(a7.ciu())
else{x=E.eKs(e,B.d(b2.a,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),K.Pd,e)
u=new D.e(a7.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
u=E.a2C(e,!1,a7.ged(),!0,e,b3.v(0,"title"),e,e,e,e,e,e,e,u,e,1,e,!1,new A.iHG(a7,a8),e,e,e,e,e,e)
t=new D.e(a7.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
t=E.a2C(e,!1,a7.giQ(),!0,e,e,e,e,e,e,e,e,e,t,e,7,3,!1,new A.iHH(a7,a8),e,e,e,e,e,e)
r=$.dn()
p=new D.e(a7.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
o=B.U(2020,1,1,0,0,0,0)
n=B.U(2040,12,31,0,0,0,0)
n=E.nsm(r,b3.v(0,"due"),o,p,n,a8.gqG(),b2.f)
p=new D.e(a7.a.c.a.c.b.b).j(a1,a2,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a3)
o=b3.v(0,"estimate")
r=C.q.G(b2.r,5,480)
o=b4.$3$error(p,new B.a7(C.F,e,e,new B.u(220,e,E.nsw(480,5,new A.iHI(a8,b2),new D.e(a7.a.c.a.c.b.b).j(a1,a2,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",a3),5,r),e),e),o)
r=a7.a.c.a.c.b.b
p=new D.e(r).j(a4,a5,"\u512a\u5148\u5ea6",a6)
r=new D.e(r).j(a4,a5,"\u512a\u5148\u5ea6",a6)
m=y.W
l=B.cu([b2.w],m)
k=B.a([],y.u)
for(j=y.C,i=0;i<3;++i){h=L.j5[i]
g=new D.e(a7.a.c.a.c.b.b)
k.push(new E.ug(h,[g.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),g.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),g.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][h.a],j))}r=b4.$2(p,E.n7X(!0,new A.iHJ(a8,b2),k,l,r,m))
p=new D.e(a7.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
m=B.a([],q)
for(l=b2.x.a,i=0;i<3;++i){f=I.hR[i]
k=new D.e(a7.a.c.a.c.b.b)
m.push(new E.bvD(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][f.a],e,e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),l.k(0,f),new A.iHK(a8,f),e))}p=b4.$2(p,new B.a7(C.F,e,e,A1.i3(m,M.av,8,8),e))
m=a7.a.c.a.c.b.b
l=b2.z
q=B.a([new B.a7(C.F,e,e,x,e),u,t,new G.a5(new A.iHL(a7,b3,b2,a8),e),n,o,r,p,new B.a7(C.F,e,e,E.eHz(e,B.d(new D.e(m).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),e,e,e,e,e,e,e,e,e,e,e,e,e,e,e),new A.iHM(a8,b2),e,!1,b2.y),e),new B.a7(C.F,e,e,E.nsF(new D.e(m).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),new A.iHN(a8,b2),e,l),e)],q)
if(l){x=b2.Q
q.push(new B.a7(C.F,e,e,E.n83(new D.e(a7.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),new A.iHO(a8),new R.ew(C.q.cs(x,60),C.q.a5(x,60),0)),e))}C.d.D(s,q)}return H.pL(!1,A.afN(B.h(s,C.k,e,C.b,C.j,24,C.c),b0,672,!0,w),new A.iHR(a7),y.X)},
$S:z+14}
A.iK8.prototype={
$3$error(d,e,f){var x=null
return E.HY(e,x,!0,x,f,x,x,x,x,d,x)},
$2(d,e){return this.$3$error(d,e,null)},
$S:349}
A.iHR.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iHG.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHH.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHL.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gS()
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
q=E.n7Q(x.a.c.a.c.gkX(),t,l,v,new A.iFR(o,s),q,s.d,n)
v=new D.e(x.a.c.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=u.v(0,"assignee")
t=new D.e(x.a.c.a.c.b.b).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
r=B.a([],r)
for(p=0;p<5;++p)r.push(I.bS[p].a)
return H.bc(M.L,B.a([new B.u(k,l,q,l),new B.u(k,l,E.n7Q(x.a.c.a.c.gkU(),u,t,v,new A.iFS(o,s),r,s.e,n),l)],y.p),M.av,C.y,M.L,24,16,l)},
$S:z+5}
A.iFR.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iFS.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iHI.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oz(C.i.a1(d))
x.W()}},
$S:91}
A.iHJ.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d.gai(d))
x.W()
return null},
$S:z+34}
A.iHK.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iHM.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:23}
A.iHN.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iHO.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=x.b.oE(d.a*60+d.b)
x.W()}},
$S:z+7}
A.kfV.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.llX.prototype={
$1(d){var x=this.a.f.gbc()
return x==null?null:x.iT()},
$S:96}
A.llW.prototype={
$1(d){return A.nkB(new A.llt(this.a))},
$S:106}
A.llt.prototype={
$1(d){var x=this.a
return new B.bw(new A.lle(x),null,x.a.c,null)},
$S:137}
A.lle.prototype={
$2(d,e){return new G.a5(new A.ll0(this.a),null)},
$S:z+21}
A.ll0.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.lkz(w,x),new A.lkA(),new A.lkB(w),new A.lkC(w,x),462,new A.lkD(w),v,null,y.N)},
$S:z+24}
A.lkD.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.lkC.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.oAe(x),this.b)},
$S:7}
A.lkA.prototype={
$1(d){return E.n7U(d,null,y.H)},
$S:z+30}
A.lkz.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new G.a5(new A.ljK(e,x),null),this.b)},
$S:89}
A.ljK.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.c_S(this.b,x,new G.ax(x,y.O))}return x},
$S:10}
A.lkB.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a.c,s=E.aYG(C.aC,v,B.d(new D.e(t.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v))
t=t.y===L.eq&&t.gjo().length!==0
x=B.b6(F.cJ4,v,v,v,v,v,v,v,v,v,v,v,v,v)
u=u.a.c.b.b
w=B.d(new D.e(u).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
return A.afN(A.oGp(Am.oY(E.a2B(C.aC,x,B.d(new D.e(u).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),K.Ba,w),!1,!1,!1,t)),v,v,!1,s)},
$S:z+10}
A.lf5.prototype={
$0(){return A.nQ9(this.a)},
$S:0}
A.lgy.prototype={
$1(d){return d.lm()},
$S:z+1}
A.lhS.prototype={
$2(d,e){var x=null
return E.nsh(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lhX(e),!0)},
$S:303}
A.lhX.prototype={
$1(d){return this.a.$0()},
$S:3}
A.ljg.prototype={
$1(d){var x=this.a.a.c
new A.lhG(d).$1(x.c)
x.W()
return null},
$S:1}
A.lhG.prototype={
$1(d){return d.c=this.a},
$S:z+1}
A.ljh.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.lji.prototype={
$0(){var x=this.a.a.c
new A.lhF().$1(x.c)
x.W()
return null},
$S:0}
A.lhF.prototype={
$1(d){return d.a=L.fm},
$S:z+1}
A.ljj.prototype={
$0(){var x=this.a.a.c
new A.lhE(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhE.prototype={
$1(d){return d.d=d.d.dW(B.cu([this.a],y.X))},
$S:z+1}
A.ljk.prototype={
$0(){var x=this.a.a.c
new A.lhD(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.lhD.prototype={
$1(d){return d.e=d.e.dW(B.cu([this.a],y.X))},
$S:z+1}
A.ljl.prototype={
$0(){return this.a},
$S:z+9}
A.ljm.prototype={
$2(d,e){var x=this.a,w=x[e]
return new G.cp(A.oz9(this.b,w,e<x.length-1),new G.ax("task-frame-row-"+w.a,y.O))},
$S:z+13}
A.l9B.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.l9C.prototype={
$0(){var x=this.a,w=this.b
return A.bq1(x,w,new A.l97(x,w,this.c))},
$S:0}
A.l97.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c.y)},
$S:0}
A.l9D.prototype={
$0(){return A.nPY(this.a,this.b)},
$S:0}
A.l8x.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+2}
A.l8y.prototype={
$1(d){return d.y},
$S:z+2}
A.l8z.prototype={
$0(){var x=this.a,w=this.b
return A.bq1(x,w,new A.l83(x,w,this.c))},
$S:0}
A.l83.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.l8A.prototype={
$0(){return A.ejw(this.a,this.b)},
$S:0}
A.l8B.prototype={
$0(){return A.nPY(this.a,this.b)},
$S:0}
A.l9X.prototype={
$3(d,e,f){var x=this.a
return E.Xk(E.xs(F.dD1,e,null,x,null),x)},
$S:z+15}
A.lgj.prototype={
$0(){var x=this.a,w=x.a.c.oH(this.b),v=x.gfi(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.n02(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.lg7(x,w))},
$S:0}
A.lg7.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.lfM.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=I.bh[w]
t.push(new E.Nh(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.Ht(new A.bmp(v.a,u),u),u,u,new A.lfz(d,v),!1,u))}return E.eID(t,u,u)},
$S:z+16}
A.lfz.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lfO.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.leM.prototype={
$0(){return A.laE(this.a)},
$S:9}
A.lde.prototype={
$1(d){return new Aj.fg(new A.lcR(this.a,this.b),null)},
$S:z+17}
A.lcR.prototype={
$2(d,e){return B.h(B.a([new G.a5(new A.lcm(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.lcm.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gS()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.G)
for(q=y.j,p=0;p<3;++p){o=L.iX[p]
n=new D.e(x.a.c.b.b)
r.push(new E.zl(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.eJY(r,u,new A.lbN(t,q),s,y.b3)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.E)
for(m=y.d,p=0;p<3;++p){o=L.j0[p]
l=new D.e(x.a.c.b.b)
n.push(new E.zl(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.eJY(n,u,new A.lbO(t,q),r,y.cL)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(I.bh[p].a)
l=x.a.c
k=y.N
m=E.n7P(j,j,l.gkX(),r,new A.lbP(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(I.bS[p].a)
return H.bc(M.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n7P(j,j,x.a.c.gkU(),l,new A.lbQ(t,q),n,j,t.d,k),j)],y.p),M.av,C.y,M.L,16,24,j)},
$S:z+5}
A.lbN.prototype={
$1(d){return this.b.$1(new A.lb3(this.a,d))},
$S:z+18}
A.lb3.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lbO.prototype={
$1(d){return this.b.$1(new A.lb1(this.a,d))},
$S:z+19}
A.lb1.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lbP.prototype={
$1(d){return this.b.$1(new A.lb0(this.a,d))},
$S:17}
A.lb0.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lbQ.prototype={
$1(d){return this.b.$1(new A.lb_(this.a,d))},
$S:17}
A.lb_.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.ldc.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Kj(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lcT(w,d),!1),E.Ec(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lcU(this.a,w,d),!1)],y.p)},
$S:195}
A.lcT.prototype={
$0(){A.nQ9(this.a)
this.b.$0()},
$S:0}
A.lcU.prototype={
$0(){var x=this.b.a.c
new A.lcn(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.lcn.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+1}
A.m3U.prototype={
$2(d,e){var x=null
return H.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+20}
A.mc_.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mc0.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mbu(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cw(r)
if(v.gaf(r)>1)C.d.D(w,v.qe(r,v.gaf(r)-1))
w.push(E.Kj(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,t,new A.mbv(d),!1))
if(v.gf9(r))w.push(v.gb5(r))
return E.bvJ(w,x,s)},
$S:z+3}
A.mbu.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbv.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lxR.prototype={
$0(){return new G.a5(new A.lxw(this.a,this.b,this.c),null)},
$S:z+6}
A.lxw.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(H.C(B.a([H.R(i,1),new B.u(280,n,A.nQD(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nQD(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.cP(m)
x=(m==null?$.cO():m).b
m=h.c
m.toString
m=E.cP(m)
if(m==null)m=$.cO()
i=h.a.c
w=i.jc(i.Q)
i=h.a.c
v=i.b.e
u=Ao.vd(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gS()
t=(i==null?C.w:i).Z(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gn4()
q=E.nsp(n,s,n,u.b,n,new D.e(i).ps(w,v),160*C.i.G(t,1,1.6),u.a,r)
m=m.a.cW
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.a.u(m),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aX(v),n,n,n,n,n,n,n,n,n,x.ch,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).oV(w,v),n,n,n,n,n,n,n,n,n,x.r.u(m),n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(H.C(B.a([q,H.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.oBJ(h,h.a.c.Q))
i=A.nQE(h)
m.push(E.Ec(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),K.aa8,!1,n,i,!1))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.oAQ(h,l)
m=l?H.C(B.a([H.R(m,2),H.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.ox7(h)
if(m==null){m=B.a([new X.hI(A.nOB(h),150,8,n),A.nOg(h)],k)
if(o!=null)m.push(o)
m.push(A.nNX(h,220))}else{i=B.aL(A.nOB(h),y.l)
if(o!=null)i.push(o)
m=B.a([new X.hI(i,150,8,n),new X.hI(B.a([A.nOg(h),A.nNX(h,Math.max(220,m*7/12-43))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.lrN.prototype={
$0(){return this.a.a.c.jW(-1)},
$S:0}
A.lrP.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.cP(p)
x=(p==null?$.cO():p).b.a
p=this.b
w=B.bd(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gS()
t=Ap.ks(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).oZ(q.Q,!0)
return B.d(t<=e.b?p:C.A.k9(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:98}
A.lrQ.prototype={
$0(){return this.a.a.c.jW(1)},
$S:0}
A.lr2.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d.o6(0,y.k))
x.W()
return null},
$S:1540}
A.lr1.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lsZ.prototype={
$0(){return A.ls1(this.a)},
$S:9}
A.lsE.prototype={
$1(d){return new A.aU5(this.a.a.c,this.b)},
$S:z+23}
A.lsD.prototype={
$1(d){var x=null
return B.a([E.Ec(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),K.aa8,!1,x,new A.lsd(this.a,d),!1)],y.p)},
$S:200}
A.lsd.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc0())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lth.prototype={
$0(){return A.lwR(this.a)},
$S:9}
A.lxn.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bvJ(B.a([E.Kj(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.lx3(d),!1),E.Ec(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lx5(d),!1)],y.p),x,v)},
$S:z+3}
A.lx3.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lx5.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lqI.prototype={
$1(d){var x=this,w=null,v=x.a,u=x.b,t=x.c,s=u.$1(t)
return B.J(w,!0,w,E.wt(w,new A.lqr(t,x.d,v,x.e,u,x.f,x.r),!1,w,B.d(v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,u.$1(t)),!1,w,w,w,w,w,!0,w,!1,w,w,w,w,w,w,w,w,w,w,w,w,w,v,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w,C.o,s)},
$S:229}
A.lqr.prototype={
$0(){return this.blG()},
blG(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.mb5(new A.lqc(p,u,r),new A.lqd(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lqd.prototype={
$1(d){var x=this,w=x.f
return new A.aVn(x.b,x.c,x.d,x.e,new A.lq2(x.a,w),null,w.l("aVn<0>"))},
$S(){return this.f.l("aVn<0>(c)")}}
A.lq2.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.lqc.prototype={
$1(d){var x=null
return B.a([E.Ec(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lq3(this.a,d),!1)],y.p)},
$S(){return this.c.l("W<b>(~([0?]))")}}
A.lq3.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.luM.prototype={
$1(d){var x=null,w="Fieldwork Studio",v=this.a,u=v.a.c.cX("maya"),t=B.d(v.a.c.cX("maya"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wt(new A.aTg(u,x),x,!1,B.d(new D.e(v.a.c.b.b).j(w,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",w),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.luN.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a,s=t.a.c.b.b,r=new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),q=B.b6(F.cIZ,x,x,this.b,x,x,x,x,x,x,x,x,x,x)
s=B.d(new D.e(s).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return B.J(x,!0,x,E.wt(new A.Ht(q,x),A.oB7(t),!1,x,s,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,r,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:229}
A.luP.prototype={
$1(d){var x=this.a
new A.lul(x,d).$0()
x.W()
return null},
$S:z+25}
A.lul.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.luQ.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).vw(d)},
$S:4}
A.luR.prototype={
$1(d){var x=this.a
new A.luk(x,d).$0()
x.W()
return null},
$S:8}
A.luk.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.luS.prototype={
$1(d){return d.c},
$S:z+26}
A.luT.prototype={
$1(d){var x=this.a
new A.luj(x,d).$0()
x.W()
return null},
$S:z+27}
A.luj.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.luU.prototype={
$1(d){var x="Standard",w=this.a.a
return d?new D.e(w.c.b.b).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"):new D.e(w.c.b.b).j(x,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",x)},
$S:304}
A.luV.prototype={
$1(d){var x=this.a
new A.lui(x,d).$0()
x.W()
return null},
$S:3}
A.lui.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.luW.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+28}
A.luX.prototype={
$1(d){var x=this.a
new A.luh(x,d).$0()
x.W()
return null},
$S:8}
A.luh.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.lwG.prototype={
$1(d){var x=null,w=this.a,v=w?"Command "+d:"Control "+d
return B.J(x,x,x,H.C(B.a([A.nsq(B.d(w?"Cmd":"Ctrl",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)),A.nsq(B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x))],y.p),C.h,x,C.b,C.f,4,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)},
$S:173}
A.luY.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("K"),x)},
$S:z+0}
A.lv_.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),this.b.$1("S"),x)},
$S:z+0}
A.lv0.prototype={
$1(d){var x=null
return E.wt(F.fqe,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.lv1.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=H.C(B.a([H.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),H.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.aa,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jGm.prototype={
$1(d){var x=this.a
x.n(new A.jGd(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jGd.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iNh.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc0(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qM(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=B.a([E.nsn($.dn(),p.v(0,"start"),m,u,o,l,q.gpC(),n),new B.a7(C.F,u,u,A.oH_(r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iMY(t)),u)],y.p)
x=p.v(0,"end")
if(x!=null)n.push(new A.dwD(x,u))
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.x)
for(l=y.F,w=0;w<3;++w){v=I.bh[w]
m.push(new E.zl(v.a,D.aW(v.b,s),l))}n.push(E.eJY(m,o,new A.iN_(t),q,y.N))
s=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
q=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
n.push(E.a2C(u,!1,u,!0,u,p.v(0,"note"),u,u,u,u,q,u,u,s,u,5,2,!1,new A.iN0(t),u,u,u,u,u,u))
return B.h(n,C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iMY.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMu(x,d).$0()
w.W()
return null},
$S:2}
A.iMu.prototype={
$0(){return this.a.gc0().c=this.b},
$S:0}
A.iN_.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMt(x,d).$0()
w.W()
return null},
$S:1}
A.iMt.prototype={
$0(){return this.a.gc0().d=this.b},
$S:0}
A.iN0.prototype={
$1(d){var x=this.a,w=x.gc0()
new A.iMr(x,d).$0()
w.W()
return null},
$S:1}
A.iMr.prototype={
$0(){return this.a.gc0().e=this.b},
$S:0}
A.m4r.prototype={
$1(d){if(d!=null)this.a.$1(d.a*60+d.b)},
$S:z+7}
A.lO3.prototype={
$0(){return new G.a5(new A.lN4(this.a),null)},
$S:z+6}
A.lN4.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gS()
x=(a3==null?C.w:a3).Z(1)
w=a5.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===I.ao?"\u060c ":" \xb7 "
a3=this.a
t=a3.a.c.gnN()
s=new D.e(a3.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
A.ell(a3,1)
r=y.Y
q=B.a([],r)
if(t.length===0)q.push(new A.lMv(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lMw(a3,t[o]))
q.push(new A.lMx(a3,t))
n=new A.VQ(s,q,Ah.il)
m=a3.a.c.gnZ()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
A.ell(a3,v?3:2)
q=B.a([],r)
if(m.length===0)q.push(new A.lMy(a3))
for(p=G.a_(m,0,y._),l=J.P(p.a),p=p.b,k=new G.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.Z())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lMz(j,a3))}q.push(new A.lMA(a3))
h=new A.VQ(s,q,Z.ny)
g=a3.a.c.gmJ()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
A.ell(a3,v?4:5)
q=B.a([],r)
if(g.length===0)q.push(new A.lMB(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.lMC(g[o],a3))
f=new A.VQ(s,q,Z.nA)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
A.ell(a3,v?2:3)
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.lMD(I.bS[o],a3))
e=new A.VQ(s,r,Z.m9)
s=a3.a.c.jw(I.iS)
d=O.lm(new A.lMF(a3,v,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.lNo()
a0=new G.cp(A.oDq(a3),a3.w)
a1=new G.cp(A.oDO(a3),a3.y)
r=a3.a.c.b.b
q=$.dn()
p=new D.e(r).gcr()[B.b5(q)-1]
l=r===I.ao?"\u060c ":" \xb7 "
q=new D.e(r).hI(q)
r=a3.c
r.toString
r=E.cP(r)
if(r==null)r=$.cO()
k=a3.c
k.toString
k=E.cP(k)
if(k==null)k=$.cO()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.a.u(k.a.cW),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.cP(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.cO():q).b.cx,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([U.lT(a2,B.a([new U.fu(a2,a2,B.a([a0,C.an,a1],p))],y.T),Y.nY,S.dC,S.fE),A.oCP(a3,n,e,t.length!==0),H.C(B.a([H.R(s.$1(B.a([h,f],p)),1),H.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.iy(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:10}
A.lMv.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lMw.prototype={
$1(d){return A.oD2(this.a,this.b,d)},
$S:58}
A.lMx.prototype={
$1(d){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:new D.e(v).nY(new B.aV(t,new A.lL4(),B.aN(t).l("aV<1>")).gaf(0),t.length)
v=v==null?x:B.d(v,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wt(F.fqd,new A.lL5(w),!1,v,u,x,x)},
$S:z+0}
A.lL4.prototype={
$1(d){return d.y},
$S:z+2}
A.lL5.prototype={
$0(){return this.a.bv(I.d7)},
$S:0}
A.lMy.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lMz.prototype={
$1(d){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aW(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.wt(new A.Ht(new A.bmp(w,t),new G.ax("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nM(q)+A.ni6(s)+s.a.c.c4(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t,t)},
$S:58}
A.lMA.prototype={
$1(d){var x=null,w=this.a
return E.wt(F.fq3,new A.lL3(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:z+0}
A.lL3.prototype={
$0(){return this.a.bv(I.fa)},
$S:0}
A.lMB.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lMC.prototype={
$1(d){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aW(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.wt(new A.Ht(F.dEg,new G.ax("today-later-lead-"+w.a,y.O)),new A.lL2(v,w),!1,B.d(new D.e(u).gcr()[B.b5(w.f)-1]+A.ni6(v)+v.a.c.c4(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x,x)},
$S:z+0}
A.lL2.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lMD.prototype={
$1(d){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aW(u,q)
q=B.d(D.aW(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jk(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aW(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.wt(new A.aTg(x,new G.ax("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v,v)},
$S:z+0}
A.lMF.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=this.a,p=new D.e(q.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten")
A.ell(q,this.b?5:4)
x=B.a([],y.Y)
if(J.fh(q.a.c.z.a[0]))x.push(new A.lL0(q))
for(w=G.a_(q.a.c.z.a[0],0,y.n),v=J.P(w.a),w=w.b,u=new G.a0(v,w),t=this.c;u.B();){s={}
r=u.c
r=r>=0?new B.v(w+r,v.gF()):B.M(B.Z())
s.a=s.b=null
s.b=r.a
s.a=r.b
x.push(new A.lL1(s,q,t,e))}return new A.VQ(p,x,As.pL)},
$S:z+29}
A.lL0.prototype={
$1(d){var x=null
return E.wt(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x)},
$S:58}
A.lL1.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=K.FT
break
case 1:x=F.aBh
break
case 2:x=K.a9x
break
case 3:x=K.FU
break
default:x=t}x=B.b6(x,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=u.b
v=w.a.c
p=B.d(new D.e(v.b.b).l5(q,v.cX(p[3])),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
w=w.a.c.b.b
s=s.a.a
v=D.aW(s[4],w)
s=s[0]
q=u.d.b
q.toString
q=new D.e(w).oS(s,q)
return E.wt(new A.Ht(x,new G.ax("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.jF(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t,t)},
$S:z+0}
A.lNo.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:60}
A.lF7.prototype={
$3$level(d,e,f){var x=f?S.fE:S.m6
return U.lT(null,B.a([new U.fu(null,null,B.a([d,C.an,e],y.p))],y.T),Y.nY,S.dC,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:170}
A.lHe.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+2}
A.lHq.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.csg(null,new A.lI1(r,t,v.c,v.d),s,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.o_(u)
t.z=s.giV()
t.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lI1.prototype={
$1(d){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a,m=B.d(n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),l=p.b,k=B.a([E.Kj(B.d(new D.e(l.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),!1,o,new A.lHQ(d),!1)],y.p),j=p.c,i=C.i.G(j,1,1.6)
j=j>1.4?4:6
x=new D.e(l.a.c.b.b).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
w=B.a([],y.K)
for(v=p.d,u=v.length,t=y.s,s=0;s<v.length;v.length===u||(0,B.H)(v),++s){r=v[s]
q=l.a.c
w.push(new E.Kk(D.aW(r.b,q.b.b),new A.lHR(d,r),o,B.a([q.c4(r.d)],t)))}return E.bvJ(k,B.J(o,o,o,new B.t(new B.D(0,1/0,0,52*i*j),E.nsk(!0,w,o,x,o),o),!1,o,o,o,o,o,!1,o,!1,o,o,o,o,o,o,o,o,o,o,o,o,o,n,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,C.o,o),m)},
$S:z+3}
A.lHQ.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lHR.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lGA.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).ob(s)
u=new D.e(u.a.c.b.b).oK(x)
t=w.e
t=w.d?t.cP:t.cW
return new B.hf(B.J(v,v,v,A9.cK(C.F,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.c.cy.cD(t,V.a5),v,C.U,v,v,v),A3.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:95}
A.lHf.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lHg.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Ec(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dDe,!1,A0.hI,s.goq(),!1)
s=u.b.length===0
x=s?t:u.c
w=E.la(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),!1,F.dCL,!1,A0.i1,x,!1)
if(u.d)v=A_.tr(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Ec(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),F.dDC,!1,t,s,!1)}s=e.d<1/0?C.a8:C.R
return B.h(B.a([new H.au(1,s,u.e,t),v],y.p),C.k,t,C.cU,C.f,12,C.c)},
$S:16}
A.lJT.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gS()
x=(o==null?C.w:o).Z(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj7().length)
t=new D.e(o.a.c.b.b).aX(this.b)
v=o.a.c.b.b
s=new A.chV(F.a9C,new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lJJ(o),A2.w6)
r=new A.chV(K.FU,new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lJB(o),A2.w7)
q=new A.eoZ(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new A6.eb(H.C(B.a([H.R(s,1),H.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(H.R(q,1))
else o.push(new B.u(p,148*C.i.G(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lJJ.prototype={
$0(){return this.a.bv(I.d7)},
$S:0}
A.lJB.prototype={
$0(){return this.a.bv(I.fa)},
$S:0}
A.lFv.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.jNa.prototype={
$1(d){return d.a===this.a.c},
$S:93}
A.lV3.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ixr.prototype={
$2(d,e){var x,w,v=null,u=B.a([],y.p),t=this.a,s=t.c
if(s>0){x=e.d
w=this.b
u.push(new B.u(16,C.i.G(x*s,2,x-1),new B.aA(Ag.rL(E.bsl(w,0),B.a([w.x2],y.a),3),!0,v,v),v))}s=this.b
u.push(new B.u(24,1,new B.aA(t.d?s.Q:s.as,!0,v,v),v))
return B.h(u,C.h,v,C.dp,C.j,0,C.c)},
$S:16}
A.m_Q.prototype={
$1(d){return new E.a2D(d,null)},
$S:z+31}
A.m_y.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.bvJ(B.a([E.Kj(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,new A.m_d(d),!1),E.la(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1,x,!0,x,new A.m_e(d),!1),E.Ec(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.m_f(d),!1)],y.p),u,v)},
$S:z+3}
A.m_d.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.m_e.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.m_f.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m0w.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lZ9.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null,j="maya",i="Fieldwork Studio",h=this.a,g=h.a.c
if(!g.f){g=g.b.b
x=B.d(new D.e(g).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
return A.afN(E.a2B(B.a([E.Ec(!1,B.d(new D.e(g).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),k,!1,k,new A.lYS(h),!1)],y.p),k,k,K.akA,x),k,k,!0,k)}g=B.a([],y.L)
for(x=G.a_(B.a([new B.v(h.w,N.aG),new B.v(h.x,N.bp),new B.v(h.y,N.bp),new B.v(h.z,N.aG)],y.U),0,y.b),w=J.P(x.a),x=x.b,v=new G.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.a
s=u.b
u=h.a.c.b.b
g.push(new E.a2E(s.a,new D.e(u).gki()[t].a,new D.e(u).gki()[t].b,s.b))}x=h.a.c
w=x.CW
v=B.a([],y.P)
for(r=0;r<4;++r){u=I.bJ[r].a
q=F.dMU[u]
p=new D.e(h.a.c.b.b)
v.push(new E.HX(new B.c4(q,k,k,k,k,k,k,k,k,k,k,k,k,k),[p.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),p.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),p.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u]))}u=h.a.c
q=u.r
p=u.as
o=new D.e(u.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
u=u.cX(j)
n=h.a.c.cX(j)
m=B.d(h.a.c.cX(j),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k)
l=h.a.c
u=B.J(k,!0,k,E.wt(new A.aTg(n,k),new A.lYT(h),!1,B.d(new D.e(l.b.b).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),k,k,k,k,k,k,k,k,k,k,k,k,k,k,k),m,k,k),!1,k,k,k,k,k,!0,k,!1,k,k,k,k,k,k,k,k,k,k,k,k,k,o+", "+u,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,k,C.o,k)
switch(l.r.a){case 0:o=A.oEg(h)
break
case 1:o=A.oAs(h)
break
case 2:o=A.oBr(h)
break
case 3:o=A.oBd(h)
break
default:o=k}return E.nsL(new E.aYT(v,q.a,new A.lYU(h),o,k,!1,F.fsL,u,p==null,k),x.gpF(),w,g)},
$S:135}
A.lYS.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(I.bj)
return null},
$S:0}
A.lYU.prototype={
$1(d){return this.a.bv(I.bJ[d])},
$S:2}
A.lYT.prototype={
$0(){return this.a.bv(I.o5)},
$S:0}
A.kNE.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz().b,u=new A.kNF(w),t=new A.kNG(v),s=t.$1(C.ae),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.I
break}return E.nsf(q,new A.kNB(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.kNC(u),new A.kND(u),L.ia,s,"Stint")},
$S:z+32}
A.kNF.prototype={
$1(d){var x=this.a
return new A.cmv(x.gfz(),x.e)},
$S:7}
A.kNG.prototype={
$1(d){var x=this.a,w=E.o5d(x.r,x.f,d)
if(x.c)return w.lD(Az.i_)
return w},
$S:z+33}
A.kNC.prototype={
$1(d){return B.a([A.nkB(this.a)],y.f)},
$S:152}
A.kND.prototype={
$1(d){return A.nkB(this.a)},
$S:106}
A.kNB.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gS()
if(q==null)q=C.w}else q=new B.c0(q)
q=r.oF(!0,q)
r=this.a
x=B.az(y.q,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a0(0,new B.cH(C.cT,!u,!1,!1,u,C.aO),new A.kNz(r))}e.toString
return new O.ho(s,B.hy(Ay.Dr(new Ac.hx(x,e,t),new A.kNA(r)),q),t)},
$S:z+22}
A.kNA.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i6()},
$S:0}
A.kNz.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.hl()},
$S:0}
A.mcE.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function installTearOffs(){var x=a._instance_0u
x(A.c09.prototype,"giw","cd",8)
var w
x(w=A.brz.prototype,"gia","hl",4)
x(w,"giq","ec",8)
x(w,"gkT","i6",4)})();(function inheritance(){var x=a.inheritMany
x(B.k,[A.c_S,A.aVn,A.aU5,A.bRj,A.cmv])
x(B.m,[A.c09,A.c9o,A.c0C,A.brz,A.edL])
x(B.dV,[A.iEK,A.iEL,A.iKi,A.iJW,A.iHR,A.iHL,A.lle,A.ll0,A.lkz,A.ljK,A.lhS,A.ljm,A.lcR,A.lcm,A.m3U,A.lxw,A.lrP,A.luW,A.lv1,A.iNh,A.lN4,A.lMF,A.lHf,A.lHg,A.lJT,A.lV3,A.ixr,A.lZ9,A.kNE,A.kNB])
x(B.d7,[A.iFi,A.iFk,A.iK8,A.iHG,A.iHH,A.iFR,A.iFS,A.iHI,A.iHJ,A.iHK,A.iHM,A.iHN,A.iHO,A.kfV,A.llX,A.llW,A.llt,A.lkD,A.lkC,A.lkA,A.lkB,A.lgy,A.lhX,A.ljg,A.lhG,A.lhF,A.lhE,A.lhD,A.l8x,A.l8y,A.l9X,A.lfM,A.lde,A.lbN,A.lbO,A.lbP,A.lbQ,A.ldc,A.lcn,A.mc_,A.mc0,A.mbu,A.lr2,A.lr1,A.lsE,A.lsD,A.lxn,A.lqI,A.lqd,A.lq2,A.lqc,A.luM,A.luN,A.luP,A.luQ,A.luR,A.luS,A.luT,A.luU,A.luV,A.luX,A.lwG,A.luY,A.lv_,A.lv0,A.jGm,A.iMY,A.iN_,A.iN0,A.m4r,A.lMv,A.lMw,A.lMx,A.lL4,A.lMy,A.lMz,A.lMA,A.lMB,A.lMC,A.lMD,A.lL0,A.lL1,A.lNo,A.lF7,A.lHe,A.lI1,A.lGA,A.jNa,A.m_Q,A.m_y,A.lYU,A.kNF,A.kNG,A.kNC,A.kND,A.mcE])
x(B.dR,[A.lf5,A.ljh,A.lji,A.ljj,A.ljk,A.ljl,A.l9B,A.l9C,A.l97,A.l9D,A.l8z,A.l83,A.l8A,A.l8B,A.lgj,A.lg7,A.lfz,A.lfO,A.leM,A.lb3,A.lb1,A.lb0,A.lb_,A.lcT,A.lcU,A.mbv,A.lxR,A.lrN,A.lrQ,A.lsZ,A.lsd,A.lth,A.lx3,A.lx5,A.lqr,A.lq3,A.lul,A.luk,A.luj,A.lui,A.luh,A.jGd,A.iMu,A.iMt,A.iMr,A.lO3,A.lL5,A.lL3,A.lL2,A.lHq,A.lHQ,A.lHR,A.lJJ,A.lJB,A.lFv,A.m_d,A.m_e,A.m_f,A.m0w,A.lYS,A.lYT,A.kNA,A.kNz])
x(B.i,[A.Ht,A.bmp,A.dHf,A.bXq,A.chV,A.VQ,A.eoZ,A.drB,A.ee3,A.aTg,A.dwD])})()
B.cz(b.typeUniverse,JSON.parse('{"c_S":{"k":[],"b":[]},"aVn":{"k":[],"b":[]},"aU5":{"k":[],"b":[]},"c0C":{"m":["aU5"]},"VQ":{"i":[],"b":[]},"brz":{"m":["cmv"]},"bRj":{"k":[],"b":[]},"cmv":{"k":[],"b":[]},"c09":{"m":["c_S"]},"c9o":{"m":["aVn<1>"]},"Ht":{"i":[],"b":[]},"bmp":{"i":[],"b":[]},"dHf":{"i":[],"b":[]},"bXq":{"i":[],"b":[]},"chV":{"i":[],"b":[]},"eoZ":{"i":[],"b":[]},"drB":{"i":[],"b":[]},"ee3":{"i":[],"b":[]},"aTg":{"i":[],"b":[]},"dwD":{"i":[],"b":[]},"edL":{"m":["bRj"]}}'))
var y=(function rtii(){var x=B.L
return{Q:x("eS"),C:x("ug<en>"),B:x("ug<uC>"),D:x("ug<xd>"),F:x("zl<l>"),d:x("zl<ek>"),j:x("zl<el>"),k:x("aX"),I:x("e2"),K:x("o<Kk>"),P:x("o<HX>"),Z:x("o<zk>"),u:x("o<ug<en>>"),V:x("o<ug<uC>>"),A:x("o<ug<xd>>"),x:x("o<zl<l>>"),E:x("o<zl<ek>>"),G:x("o<zl<el>>"),z:x("o<R6>"),o:x("o<Ni>"),L:x("o<a2E>"),a:x("o<f>"),R:x("o<fM>"),e:x("o<cG>"),c:x("o<de>"),U:x("o<+(dN<m<k>>,jv)>"),f:x("o<d5<@>>"),s:x("o<l>"),T:x("o<fu>"),p:x("o<b>"),Y:x("o<b(A)>"),r:x("al<fk>"),J:x("al<m<k>>"),g:x("al<c0C>"),t:x("al<brz>"),w:x("eT"),W:x("en"),b:x("+(dN<m<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aX,p3,x,l,+(l,l,l,l))"),_:x("+date,end,id,note,project,start(aX,x,l,+(l,l,l,l),l,x)"),q:x("h_"),aa:x("ef"),N:x("l"),cL:x("ek"),b3:x("el"),m:x("uC"),aG:x("xd"),v:x("lE<l>"),O:x("ax<l>"),l:x("b"),h:x("b(A)"),y:x("A"),i:x("r"),S:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){var x=a.makeConstList
F.bkH=new E.afQ(null,56,null)
F.cIH=new B.j(57367,"CarbonIcons","carbon_ui",!1)
F.cIN=new B.j(57397,"CarbonIcons","carbon_ui",!1)
F.cIO=new B.j(57400,"CarbonIcons","carbon_ui",!1)
F.cIW=new B.j(57409,"CarbonIcons","carbon_ui",!1)
F.a9C=new B.j(57414,"CarbonIcons","carbon_ui",!1)
F.cIZ=new B.j(57418,"CarbonIcons","carbon_ui",!1)
F.aBh=new B.j(57430,"CarbonIcons","carbon_ui",!1)
F.aBi=new B.j(57433,"CarbonIcons","carbon_ui",!1)
F.cJ1=new B.j(57434,"CarbonIcons","carbon_ui",!1)
F.cJ4=new B.j(57448,"CarbonIcons","carbon_ui",!1)
F.cJ5=new B.j(57450,"CarbonIcons","carbon_ui",!1)
F.cIB=new B.j(57352,"CarbonIcons","carbon_ui",!1)
F.dCL=new B.c4(F.cIB,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dCR=new B.c4(K.a9x,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dD1=new B.c4(K.a9D,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dDa=new B.c4(K.FT,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cIG=new B.j(57366,"CarbonIcons","carbon_ui",!1)
F.dDe=new B.c4(F.cIG,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.aCK=new B.c4(K.FU,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dDC=new B.c4(F.aBh,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dDD=new B.c4(F.aBi,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cIM=new B.j(57393,"CarbonIcons","carbon_ui",!1)
F.dDP=new B.c4(F.cIM,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cJ2=new B.j(57437,"CarbonIcons","carbon_ui",!1)
F.dE2=new B.c4(F.cJ2,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.dEg=new B.c4(K.aBd,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.cIX=new B.j(57411,"CarbonIcons","carbon_ui",!1)
F.cJ3=new B.j(57438,"CarbonIcons","carbon_ui",!1)
F.dMU=x([F.cIX,F.a9C,K.FU,F.cJ3],B.L("o<j>"))
F.fpY=new A.dHf(Af.kR)
F.fq3=new A.Ht(F.aCK,null)
F.dDQ=new B.c4(F.a9C,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fqd=new A.Ht(F.dDQ,Ai.oS)
F.cIU=new B.j(57406,"CarbonIcons","carbon_ui",!1)
F.dDk=new B.c4(F.cIU,null,null,null,null,null,null,null,null,null,null,null,null,null)
F.fqe=new A.Ht(F.dDk,null)
F.fsL=new A.ee3(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"phS","oca",()=>{var w,v,u=B.a([],B.L("o<dX>"))
for(w=$.nq8(),v=0;v<6;++v)u.push(w[v].d)
return u})
x($,"peV","oaD",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.oca(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["i+VyB8r7Dv45RGeR1TGx0dwfzew="]=a.current})($__dart_deferred_initializers__);