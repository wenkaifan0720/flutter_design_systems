((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,Ae,Af,Ag,Ah,Ai,Aj,Ak,Z,H,Al,A4,Am,V,An,Ao,Ap,Aq,Ar,A5,As,At,Au,S,Av,T,Aw,A={
nlo(d){var x,w,v,u,t=null,s=Q.wD(d.a.c).a,r=s[3],q=s[1],p=s[0],o=s[2]
s=d.a.c.b.b
x=new D.e(s).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
s=new D.e(s).aZ(r)
w=q===0
v=w?t:new D.e(d.a.c.b.b).aZ(Math.abs(q))
A:{if(0===q){u=t
break A}if(q>0){u=N.e4
break A}u=N.eY
break A}s=A.fjN(v,w?t:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),t,x,t,u,s)
x=d.a.c.b.b
v=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aZ(p)
return B.a([s,A.fjN(t,t,new D.e(d.a.c.b.b).q4(o),v,t,t,x)],y.o)},
o2y(d){var x,w,v,u=null,t=d.a.c.glu().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pz(x.gpN(),t)
x=A.fjN(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,u,x)
break A}return x},
nko(d,e,f){var x=null
return new A.doK(B.a([E.bB5(B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.fh4(new B.a7(C.aV,x,x,f,x),x)],y.p),x)},
nl2(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wB(d.a.c),t=d.a.c,s=t.b.b
return A.nko(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.bAU(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).gkY(),Q.wC(t),null))},
nku(a1,a2){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Estimate and actual time",k="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",j="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",i="Gesch\xe4tzte und tats\xe4chliche Zeit",h=new D.e(a1.a.c.b.b).j(l,k,j,i),g=y.p,f=B.a([],g),e=a1.a.c.glu().length,d=a1.a,a0=a1.c
if(e===0){g=new D.e(d.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
a0.toString
a0=E.d4(a0)
f.push(B.d(g,m,m,m,m,m,m,m,m,m,(a0==null?$.d2():a0).b.w,m,m,m,m,m))}else{e=new D.e(d.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
a0.toString
a0=E.d4(a0)
e=B.d(e,m,m,m,m,m,m,m,m,m,(a0==null?$.d2():a0).b.w,m,m,m,m,m)
d=new D.e(a1.a.c.b.b).j(l,k,j,i)
a0=B.a([],y.q)
for(x=Q.wz(a1.a.c),w=x.length,v=y.f,u=0;u<x.length;x.length===w||(0,B.H)(x),++u){t=x[u]
s=B.a([],v)
for(r=t.b,q=r.length,p=0;p<r.length;r.length===q||(0,B.H)(r),++p){o=r[p]
n=o.b
if(n!=null)s.push(new B.v(o.a/60,n/60))}a0.push(new E.arR(t.a,s))}x=a1.a.c
w=new D.e(x.b.b).gna()
C.d.D(f,B.a([e,E.n7j(new A.jW4(a1),a2,d,Q.wA(x),a0,w)],g))}return A.nko(a1,h,B.h(f,C.k,m,C.b,C.j,12,C.c))},
o5X(d){var x=null
return AT.w3(B.J(x,x,x,B.u0(C.n,x,d.f,C.e0,B.uY(),new A.kYN(d),x,x,C.jb,!1,x,C.jr),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.kYO(d),y.H)},
o5p(d){return new A.kSA(d)},
nmG(d){var x
d.e.fN(M.dt)
x=d.a.c
new A.kTX().$1(x.c)
x.W()},
nmR(d){var x,w,v,u,t,s,r,q,p=null,o=d.a.c,n=o.c,m=o.gjx(),l=J.hf(d.a.c.z.a[3])&&n.gno()
o=d.a.c
x=o.b.b
w=B.d(new D.e(x).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
x=new D.e(x).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren")
v=y.p
u=E.b0N(B.a([E.Rq(E.yY(B.b2(AQ.pU,p,p,p,p,p,p,p,p,p,p,p,p,p),o.ge_(),!1,p,x),x),d.giM()],v),p,w)
t=new A.kVc()
w=d.a.c.b.b
x=new D.e(w).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=B.J(p,p,p,E.n7l(d.e,new D.e(w).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID"),p,new A.kVU(d)),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,x,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
w=A.o5a(d)
o=n.gj6()
s=d.a
if(o===0)o=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{o=s.c.b.b
o=new D.e(o).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(o).dI(n.gj6())+")"}w=E.ks(B.d(o,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),V.Fy,!1,p,w)
o=d.a.c
s=o.e
r=B.b2(s?Y.eh:Ao.tf,p,p,p,p,p,p,p,p,p,p,p,p,p)
o=o.b.b
o=B.a([x,A8.tH(w,p,p,8,E.ks(B.d(s?new D.e(o).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(o).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),r,!1,p,new A.kVV(d)),8)],v)
if(n.gj6()>0){x=B.a([],v)
w=n.a
if(w!==L.fo)x.push(t.$2(new D.e(d.a.c.b.b).tU(w),new A.kVW(d)))
for(w=n.d,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.ca(s),new A.kVX(d,s)))}for(w=n.e,w=w.gaO(w);w.B();){s=w.gF()
x.push(t.$2(d.a.c.d0(s),new A.kVY(d,s)))}o.push(Aa.i4(x,M.au,8,8))}if(d.a.c.e)o.push(A.o4m(d))
x=d.a
if(l){x=x.c.b.b
w=B.d(new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
s=B.d(new D.e(x).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
r=A.o5p(d)
q=E.a3b(B.a([E.ks(B.d(new D.e(x).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,p,r)],v),Ay.aAF,s,w,p)}else{x=x.c.b.b
w=B.d(new D.e(x).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)
q=E.a3b(C.aE,I.dwR,B.d(new D.e(x).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),w,K.td)}x=d.a.c
if(x.y!==L.es){o=B.aL(o,y.l)
o.push(d.kc(new A.kVZ(q)))
return E.mKK(new A.GR(B.h(o,C.k,p,C.b,C.j,16,C.c),u,p,!0,1136,p),x.ge_())}o=B.aL(o,y.l)
w=m.length
if(w===0)o.push(q)
else o.push(E.bB5(B.d(new D.e(d.a.c.b.b).oz(w),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),!0))
return E.mKK(new A.GR(B_.tn(0,p,C.n,p,C.u,p,M.h6,p,p,p,!1,p,C.x,!1,B.a([new Ad.oa(B.h(o,C.k,p,C.b,C.j,16,C.c),p),Ba.L2(new A.kW_(m,d),m.length,p),I.eP_],v)),u,p,!1,1136,p),x.ge_())},
o4m(d){var x,w,v,u,t,s,r,q,p=null,o=y.N,n=A.nmd(d,S.fJ(d.a.c.d,o)),m=d.a.c
m=B.J(p,p,p,E.cDF(p,B.d(new D.e(m.b.b).oC(S.fJ(m.d,o).a.a),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),p,!1,K.a85),!1,p,p,p,p,p,!1,p,!1,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,!0,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,C.o,p)
x=d.a.c
w=y.p
x=F.bf(M.K,B.a([m,E.Rn(B.d(new D.e(x.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),x.goB())],w),M.az,C.y,M.K,8,8,p)
m=new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
v=B.a([],w)
for(u=y.v,t=0;t<3;++t){s=n[t]
r=d.a.c
q=B.ml(o)
q.D(0,r.d)
r=new S.lO(q,u).gag(0)===0?p:s.d
v.push(new E.HG(K.b2U,r,new B.N(s.a,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),s.c,s.x,!1,p))}return B.h(B.a([x,E.n7v(v,new A.kMX(d,n),m)],w),C.k,p,C.b,C.j,8,C.c)},
o4A(d,e,f){var x,w,v,u,t,s,r,q=null,p=e.a,o=y.N,n=B.cs([p],o),m=d.a.c
if(m.e)x=S.fJ(m.d,o).a.k(0,p)
else{o=m.as
x=(o==null?q:o.b.a)===p}o=d.a.c
o=o.e?new A.GF(E.mKD(q,q,C.m,x),q):new A.aPP(o.d0(e.e),q)
m=d.a.c
w=B.d(D.aX(e.b,m.b.b),q,q,4,q,q,q,q,q,q,q,q,q,q,q,q)
m=m.ca(e.d)
v=d.a.c.b.b
u=v===G.ao?"\u060c ":" \xb7 "
v=B.d(m+u+new D.e(v).hK(e.f),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
m=d.a.c
u=m.e
t=u?q:Ax.aeK
s=E.x8(new B.a4(!0,o,q),new A.kNn(d,e),x,v,w,t)
if(u)s=new B.cW(B.J(q,q,x,s,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),q)
o=m.b.b
m=e.y?new D.e(o).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen"):new D.e(o).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
o=B.a([new Ab.er(m,q,new A.kNo(d,n,e),!1,q),new Ab.er(new D.e(o).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),q,new A.kNp(d,n),!0,q)],y.C)
r=E.n7o(d.a.c.e?s:new B.ad(C.aK,q,C.a0,C.n,B.a([s,new B.n(Aj.yH,A.o4J(d,n,p),q)],y.p),q),o)
if(!f)return r
return B.h(B.a([r,I.ayT],y.p),C.k,q,C.b,C.j,0,C.c)},
nmd(d,e){var x,w,v,u,t=null,s=e.gf8(e)&&J.nl(d.a.c.z.a[3],new A.kMh(e)).cJ(0,new A.kMi()),r=d.a
if(s){x=r.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=r.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}u=B.b2(s?An.Kv:Y.cU,t,t,t,t,t,t,t,t,t,t,t,t,t)
r.toString
w=w.b.b
return B.a([new X.cT(x,t,u,new A.kMj(d,e,s),t,t,t,t,!1,!1),new X.cT(new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),t,I.dxo,new A.kMk(d,e),t,t,t,t,!1,!1),new X.cT(new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),t,At.SU,new A.kMl(d,e),t,t,t,t,!0,!1)],y.r)},
o4J(d,e,f){var x="Task actions",w="\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629",v="Aufgabenaktionen",u=d.a.c.b.b,t=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v),s=u===G.ao?"\u060c ":" \xb7 "
u=new D.e(u).j(x,w,"\u30bf\u30b9\u30af\u306e\u64cd\u4f5c",v)
return E.fii(new A.kO4(t+s+f),A.nmd(d,e),u)},
blp(d,e,f){var x=0,w=B.aq(y.H),v,u,t
var $async$blp=B.ar(function(g,h){if(g===1)return B.an(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cK(),$async$blp)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ao(v,w)}})
return B.ap($async$blp,w)},
nmv(d,e){return A.blp(d,e,new A.kTJ(d,e))},
e8m(d,e){var x=0,w=B.aq(y.H),v,u,t
var $async$e8m=B.ar(function(f,g){if(f===1)return B.an(g,w)
for(;;)switch(x){case 0:t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lMp(null,new A.kTs(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),y.N),$async$e8m)
case 2:u=g
x=u!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.blp(d,e,new A.kTb(d,e,u)),$async$e8m)
case 5:case 4:return B.ao(null,w)}})
return B.ap($async$e8m,w)},
kOu(d){return A.o4V(d)},
o4V(d){var x=0,w=B.aq(y.H),v,u,t,s
var $async$kOu=B.ar(function(e,f){if(e===1)return B.an(f,w)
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
return B.ae(A.lMp(new A.kQY(u,d),new A.kQI(u,d),new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,new D.e(t).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter"),y.H),$async$kOu)
case 2:return B.ao(null,w)}})
return B.ap($async$kOu,w)},
o5a(d){return new A.kSi(d)},
obK(d){return new H.a6(new A.lFu(d),null)},
lMp(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.ab,y.w).w.a.a<600){x=B.aC(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.lMX(x,i))
if(v==null)v=C.aE
return E.nBZ(new A.lMY(e),g,v,w,i)}return E.emb(new A.lMZ(d,h,e,f,i),g,!1,i)},
np7(d,e,f,g,h){var x,w,v,u=null,t=B.a([],y.p)
for(x=g.length,w=0;w<g.length;g.length===x||(0,B.H)(g),++w){v=g[w]
t.push(new E.b0P(h.k(0,v),new A.lFE(f,h,v),new B.N(d.$1(v),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),!1,u))}return E.n6X(t,u,u,e)},
o6R(d){var x,w,v,u,t,s,r,q=null,p="Zeiterfassung",o=d.a.c,n=o.w
o=new D.e(o.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p)
x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?q:x.gT()
x=(x==null?C.w:x).a1(1)
w=y.p
v=B.a([],w)
for(u=0;u<2;++u){t=A7.eJ[u]
s=new D.e(d.a.c.b.b)
v.push(new B.N([s.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),s.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][t.a],q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q))}r=E.mKM(x>1.4,new A.l9o(d),n.a,o,v)
o=B.d(new D.e(d.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
o=E.b0N(B.a([d.giM()],w),q,o)
return new A.GR(d.kc(new A.l9p(r,d,n)),o,q,!0,1136,q)},
nn5(d){var x,w,v=null,u=d.a.c,t=new D.e(u.b.b).qv(u.Q)
u=d.a.c.b.b
x=new D.e(u).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche")
x=E.Rq(E.yY(B.b2(AU.qQ,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.l3n(d),!1,v,x),x)
w=F.R(B.J(v,v,v,new B.a4(!0,new H.a6(new A.l3o(d,t),v),v),!1,v,v,v,v,v,!1,v,!1,v,v,v,v,v,v,v,v,v,v,v,v,v,t,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),1)
u=new D.e(u).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche")
return F.B(B.a([x,w,E.Rq(E.yY(B.b2(AV.qP,v,v,v,v,v,v,v,v,v,v,v,v,v),new A.l3p(d),!1,v,u),u)],y.p),C.h,v,C.b,C.j,8,v,v)},
o6h(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4=null,a5=a6.c
a5.toString
a5=E.d4(a5)
if(a5==null)a5=$.d2()
x=a6.c
x.toString
x=E.d4(x)
w=(x==null?$.d2():x).a
x=a6.a.c
v=x.Q
u=x.mA(v)
if(u.length===0)return E.a3b(C.aE,Au.tg,a4,B.d(new D.e(a6.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4)
x=a6.a.c.pJ(v,a7)
t=y.p
s=B.a([],t)
for(r=a6.a.c.nt(v),q=r.length,a5=a5.b.f,p=w.r,o=y.R,n=w.w,m=0;m<r.length;r.length===q||(0,B.H)(r),++m){l=r[m]
k=new D.e(a6.a.c.b.b).nK(l)
j=a6.a.c
i=j.b.b
h=i===G.ao?"\u060c ":" \xb7 "
j=new D.e(i).aZ(j.hC(v)[B.b7(l)-1])
j=B.a([new B.bQ(h+j,a4,a4,C.a2,a4,a4,a4,a4,a4,a4,new B.aD(!0,n,a4,a4,a4,a4,a4,C.aH,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4))],o)
i=B.a([],t)
for(h=C.d.gaO(u),g=new B.m3(h,new A.l2M(l));g.B();){f=h.gF().a
e=f[4]
d=a6.a.c.b.b
a0=D.aX(f[3],d)
d=new D.e(d).fV(f[5])
a1=new D.e(a6.a.c.b.b).fV(f[1])
a2=a6.a.c
a3=a2.b.b===G.ao?"\u060c ":" \xb7 "
i.push(new E.XF(new B.N(a0,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),new B.N(d+"\u2013"+a1+a3+a2.ca(f[4]),a4,a4,a4,a4,a4,a4,a4,a4,a4,2,a4,a4,a4,a4,a4,a4),new A.GF(new A.bhV(e,a4),a4),new B.N(new D.e(a6.a.c.b.b).aZ(f[1]-f[5]),a4,a5.cF(p,Z.a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),a4,!1,a4))}s.push(E.n73(B.h(i,C.k,a4,C.b,C.j,0,C.c),new B.N(a4,new B.bQ(k,j,a4,C.a2,a4,a4,a4,a4,a4,a4,a4),a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4,a4),l))}return E.n6S(s,x,B6.dK,!0,new A.l2N(a6,v),y.k)},
o70(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m="Hours logged",l="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",k="\u8a18\u9332\u3057\u305f\u6642\u9593",j="Erfasste Stunden",i=y.k,h=J.kt(7,i)
for(x=0;x<7;++x)h[x]=B.U(B.am(e),B.au(e),B.aF(e)+x,0,0,0,0)
w=d.a.c.hC(e)
v=y.s
u=B.a([],v)
for(i=H.a_(h,0,i),t=J.P(i.a),i=i.b,s=new H.a0(t,i);s.B();){r=s.c
r=r>=0?new B.v(i+r,t.gF()):B.M(B.X())
q=d.a.c.b.b
u.push(new D.e(q).gct()[B.b7(r.b)-1]+" "+new D.e(q).aZ(w[r.a]))}i=d.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gT()
i=(i==null?C.w:i).a1(12)
t=d.a.c.b.b
s=new D.e(t).j(m,l,k,j)
t=C.d.aE(u,new D.e(t).j(", ","\u060c ","\u3001",", "))
v=B.a([],v)
for(p=0;p<7;++p){o=h[p]
u=d.a.c.b.b
v.push(u===G.ao?G.ci[B.b7(o)-1]:new D.e(u).gct()[B.b7(o)-1])}u=new D.e(d.a.c.b.b).j(m,l,k,j)
r=B.a([],y.c)
for(p=0;p<7;++p)r.push(w[p]/60)
u=B.a([new E.a35(u,r)],y.P)
r=new D.e(d.a.c.b.b).j(m,l,k,j)
return B.J(n,n,n,new B.a4(!0,E.n6U(180*C.i.H(i/12,1,1.6),v,r,u),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,s,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,t)},
l3Y(d){var x=0,w=B.aq(y.H),v,u,t
var $async$l3Y=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:u=new B.ak(null,y.E)
t=d.c
t.toString
v=d.a.c.b.b
x=2
return B.ae(A.lMp(new A.l4h(u,d),new A.l4i(d,u),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),y.y),$async$l3Y)
case 2:if(f===!0&&d.c!=null){t=d.c
t.toString
E.mB8(t,B.d(new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null,null,null,null,null,null,null,null,null,null,null,null,null,null),null,null)}return B.ao(null,w)}})
return B.ap($async$l3Y,w)},
l4G(d){return new A.l4Q(d)},
o6r(d){return new A.l5_(d)},
l8l(d){var x=0,w=B.aq(y.H),v
var $async$l8l=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:v=d.c
v.toString
x=2
return B.ae(E.emb(new A.l8P(d),v,!0,y.y),$async$l8l)
case 2:if(f===!0&&d.c!=null){v=d.a.c
v.f=!1
v.fg(G.bk)}return B.ao(null,w)}})
return B.ap($async$l8l,w)},
mQp(d,e,f,g,h,i,j){var x=null,w=f.$1(i),v=B.d(e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=f.$1(i),t=d.c
t.toString
t=E.d4(t)
return B.J(x,!0,x,E.x8(x,new A.l2F(i,d,e,h,f,g,j),!1,x,v,B.d(u,x,x,x,x,x,x,x,x,x,(t==null?$.d2():t).b.w,x,x,x,x,x)),!1,x,x,x,x,x,!0,x,!1,x,x,x,x,x,x,x,x,x,x,x,x,x,e,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,w)},
o6E(a0){var x,w,v,u,t,s,r,q,p,o,n,m=null,l="Fieldwork Studio",k="Sign out",j="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",i="Abmelden",h="Weekly target",g="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",f="Wochenziel",e=a0.a.c.b,d=a0.c
d.toString
d=E.d4(d)
x=(d==null?$.d2():d).a.at
d=a0.a.c
w=new D.e(d.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
d=d.d0("maya")
v=B.d(a0.a.c.d0("maya"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=a0.a.c.b.b
v=E.x8(new A.aPP(d,m),m,!1,B.d(new D.e(u).j(l,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",l),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v,m)
d=new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i)
t=B.b2(AX.qR,m,m,x,m,m,m,m,m,m,m,m,m,m)
u=B.d(new D.e(u).j(k,j,"\u30ed\u30b0\u30a2\u30a6\u30c8",i),m,m,m,m,m,m,m,m,m,B.dk(m,m,x,m,m,m,m,m,m,m,m,m,m,m,m,m,m,!0,m,m,m,m,m,m,m,m),m,m,m,m,m)
s=y.p
r=E.b0T(B.a([v,B.J(m,!0,m,E.x8(new A.GF(t,m),A.o6r(a0),!1,m,u,m),!1,m,m,m,m,m,!0,m,!1,m,m,m,m,m,m,m,m,m,m,m,m,m,d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m,C.o,m)],s),B.d(w,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
w=a0.a.c.b.b
d=new D.e(w).j("Preferences","\u0627\u0644\u062a\u0641\u0636\u064a\u0644\u0627\u062a","\u500b\u4eba\u8a2d\u5b9a","Pers\xf6nliche Einstellungen")
w=A.mQp(a0,new D.e(w).j("Theme","\u0627\u0644\u0645\u0638\u0647\u0631","\u30c6\u30fc\u30de","Erscheinungsbild"),new D.e(w).gEO(),new A.l7o(e),L.iB,e.a,y.h)
u=new D.e(a0.a.c.b.b).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=e.d
v=t==null?0:t
q=E.b0T(B.a([w,A.mQp(a0,u,new A.l7p(a0),new A.l7r(e),Bb.zB,v,y.cb),A.mQp(a0,new D.e(a0.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache"),new A.l7s(),new A.l7t(e),G.i9,e.b,y.G)],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=B.d(new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
u=e.e
p=E.b0T(B.a([new A.aRD(B.Q(E.n72(new A.l7u(a0),60,5,new A.l7v(e),new D.e(d).j(h,g,"\u9031\u306e\u76ee\u6a19\u6642\u9593",f),1,u/60),m,m),m)],s),v)
v=new A.l8d(a0,P.eC())
u=a0.a.c.b.b
d=new D.e(u).j("Commands","\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
o=E.b0T(B.a([E.x8(m,m,!1,m,B.d(new D.e(u).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.f9)),E.x8(m,m,!1,m,B.d(new D.e(a0.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m),v.$1(C.cX))],s),B.d(d,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
d=a0.a.c.b.b
v=new D.e(d).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint")
n=E.b0T(B.a([E.x8(I.fdx,m,!1,m,B.d(new D.e(d).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),m,m,8,m,m,m,m,m,m,m,m,m,m,m,m),m)],s),B.d(v,m,m,m,m,m,m,m,m,m,m,m,m,m,m,m))
v=B.d(new D.e(a0.a.c.b.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),m,m,m,m,m,m,m,m,m,m,m,m,m,m,m)
return new A.GR(new H.a6(new A.l7w(r,p,n,q,o,a0),m),E.b0N(B.a([a0.giM()],s),m,v),m,!0,1136,m)},
mQA(d){var x=d.c
x.toString
x=B.S(x,C.z)
x=x==null?null:x.gT()
if((x==null?C.w:x).a1(1)>=1.5)x="\n"
else x=d.a.c.b.b===G.ao?"\u060c ":" \xb7 "
return x},
o9o(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten")
v=E.b0N(B.a([E.Rq(E.yY(B.b2(AM.ok,x,x,x,x,x,x,x,x,x,x,x,x,x),d.gis(),!1,x,w),w),new H.co(d.giM(),d.z)],y.p),x,v)
return new A.GR(d.kc(new A.loZ(d)),v,x,!0,1136,x)},
o86(d,e,f,g){var x=null,w=new A.lgq()
return B.h(B.a([w.$2(E.bB5(B.d(e.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),E.bB5(B.d(f.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1)),w.$3$level(B.jp(e.x6(),d.x,x,x),f.x6(),g)],y.p),C.k,x,C.b,C.j,0,C.c)},
o8O(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=null,k=d.a.c,j=k.z.a[4],i=k.jq("maya")
k=j==null
x=!k&&i!=null
w=d.a.c.gj9()
v=B.aM(w).l("aV<1>")
u=B.aL(new B.aV(w,new A.lie(j),v),v.l("b4.E"))
w=d.c
w.toString
w=E.d4(w)
t=(w==null?$.d2():w).a
w=d.c
w.toString
w=E.d4(w)
s=(w==null?$.d2():w).b
r=B.hQ(d.a.c.z.a[0])
w=d.c
w.toString
w=B.S(w,C.z)
w=w==null?l:w.gT()
q=(w==null?C.w:w).a1(1)
w=new A.lhP(d,j,s,x,t)
v=d.c
v.toString
v=B.S(v,C.z)
v=v==null?l:v.gT()
if(v==null)v=C.w
p=s.x
o=p.r
o.toString
o=v.a1(o)
v=C.i.H(q,1,1.35)
n=d.a
n=x?new D.e(n.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=y.p
p=F.B(B.a([new A.dz3(o*0.3,new A.c_5(x,10*v,AG.nt),l),new F.at(1,C.T,B.d(n,AH.mo,l,l,l,l,l,l,l,l,p.u(x?t.r:t.w),l,l,l,l,l),l)],m),C.df,l,C.b,C.j,8,C.aN,l)
v=d.a
if(x){v=v.c.b.b
v=D.aX(i.b,v)}else v=new D.e(v.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
o=x?t.r:t.w
o=B.a([p,B.d(v,L.jt,l,l,l,l,l,l,l,l,s.e.u(o),l,l,l,l,l)],m)
if(x)o.push(B.d(d.a.c.ca(i.d)+A.mQA(d)+new D.e(d.a.c.b.b).oD(j.a),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))
else{if(r!=null){v=r.a
v=v[1]===G.lk&&v[3]==="maya"}else v=!1
if(v){v=d.a.c
o.push(B.d(new D.e(v.b.b).lf(r,v.d0(r.a[3])),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}else if(u.length===0)o.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),l,l,l,l,l,l,l,l,l,s.w,l,l,l,l,l))}v=B.h(o,C.k,l,C.b,C.j,4,C.c)
p=d.a
if(k)k=w.$1(p.c.a.e.$0())
else{k=p.c.jF(C.eD)
k=O.lr(new A.lif(w),d.a.c.a.e.$0(),k,y.k)}return new H.a6(new A.lig(d,u,new A.liJ(x,d,q,u),x,E.fh4(B.h(B.a([v,k],m),C.k,l,C.cQ,C.j,8,C.c),AF.lj)),L.iR)},
o97(d){var x=$.du(),w=B.U(B.am(x),B.au(x),B.aF(x)+(1-B.b7(x)),0,0,0,0)
return new H.a6(new A.ll5(d,d.a.c.jd(w),d.a.c.hC(w)),null)},
o8t(d,e){var x,w,v,u,t,s,r,q=null,p=d.a.c,o=p.z.a[4]
o=o==null?q:o.b
x=e.a
w=p.ca(e.d)
v=D.aX(e.b,d.a.c.b.b)
p=y.O
u=e.y
if(u){t=d.c
t.toString
t=E.d4(t)
t=B.dk(q,q,(t==null?$.d2():t).a.w,q,C.kp,q,q,q,q,q,q,q,q,q,q,q,q,!0,q,q,q,q,q,q,q,q)}else t=q
t=B.d(v,q,q,q,q,q,q,q,q,q,t,q,q,q,q,q)
s=B.d(w,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
r=E.mKD(q,q,C.m,u)
o=o===x?B.J(q,q,q,I.fdr,!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q):q
return new B.cW(B.J(q,q,u,E.x8(new B.a4(!0,new A.GF(r,new H.aw("today-plan-lead-"+x,p)),q),new A.lgJ(d,e),!1,s,t,o),!1,q,q,q,q,q,!1,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q),new H.aw("plan-"+x,p))},
ofl(d){var x,w=C.A.ln(C.A.c7(d),B.f5("\\s+",!0,!1))
if(w.length===0||C.d.gai(w).length===0)return""
x=B.o4(new B.o8(C.d.gai(w)).gai(0))
if(w.length===1)return x
return x+B.o4(new B.o8(C.d.gb7(w)).gai(0))},
mxi(d){var x=0,w=B.aq(y.l),v
var $async$mxi=B.ar(function(e,f){if(e===1)return B.an(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nA_(),$async$mxi)
case 3:v=new A.bMc(d,null)
x=1
break
case 1:return B.ao(v,w)}})
return B.ap($async$mxi,w)},
bUR:function bUR(d,e,f){this.c=d
this.d=e
this.a=f},
bV7:function bV7(){var _=this
_.e=_.d=$
_.c=_.a=null},
imw:function imw(d){this.a=d},
imx:function imx(d){this.a=d},
in5:function in5(d){this.a=d},
in6:function in6(d){this.a=d},
is9:function is9(d,e){this.a=d
this.b=e},
irx:function irx(d,e,f){this.a=d
this.b=e
this.c=f},
io6:function io6(d){this.a=d},
ire:function ire(d){this.a=d},
irf:function irf(d,e){this.a=d
this.b=e},
irg:function irg(d,e){this.a=d
this.b=e},
io5:function io5(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
inD:function inD(d,e){this.a=d
this.b=e},
inE:function inE(d,e){this.a=d
this.b=e},
irh:function irh(d,e){this.a=d
this.b=e},
iri:function iri(d,e){this.a=d
this.b=e},
irj:function irj(d,e){this.a=d
this.b=e},
io2:function io2(d,e){this.a=d
this.b=e},
io3:function io3(d,e){this.a=d
this.b=e},
io4:function io4(d){this.a=d},
aRD:function aRD(d,e){this.c=d
this.a=e},
ddY:function ddY(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
i0h:function i0h(d){this.a=d},
jW4:function jW4(d){this.a=d},
doK:function doK(d,e){this.c=d
this.a=e},
TW:function TW(d,e,f){this.dH$=d
this.ae$=e
this.a=f},
c5Q:function c5Q(d,e,f,g,h){var _=this
_.cw$=d
_.a0$=e
_.bz$=f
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
jPX:function jPX(d){this.a=d},
jQ1:function jQ1(d){this.a=d},
jQ_:function jQ_(d){this.a=d},
jQ0:function jQ0(d){this.a=d},
jPZ:function jPZ(d){this.a=d},
jPY:function jPY(d){this.a=d},
kYO:function kYO(d){this.a=d},
kYN:function kYN(d){this.a=d},
kYE:function kYE(d){this.a=d},
kYq:function kYq(d){this.a=d},
kYc:function kYc(d){this.a=d},
kXq:function kXq(d){this.a=d},
kXp:function kXp(d,e){this.a=d
this.b=e},
kXn:function kXn(){},
kXl:function kXl(d,e){this.a=d
this.b=e},
kWT:function kWT(d,e){this.a=d
this.b=e},
kXo:function kXo(d){this.a=d},
kSA:function kSA(d){this.a=d},
kTX:function kTX(){},
kVc:function kVc(){},
kVh:function kVh(d){this.a=d},
kVU:function kVU(d){this.a=d},
kUz:function kUz(d){this.a=d},
kVV:function kVV(d){this.a=d},
kVW:function kVW(d){this.a=d},
kUy:function kUy(){},
kVX:function kVX(d,e){this.a=d
this.b=e},
kUw:function kUw(d){this.a=d},
kVY:function kVY(d,e){this.a=d
this.b=e},
kUv:function kUv(d){this.a=d},
kVZ:function kVZ(d){this.a=d},
kW_:function kW_(d,e){this.a=d
this.b=e},
kMX:function kMX(d,e){this.a=d
this.b=e},
kMT:function kMT(d){this.a=d},
kNn:function kNn(d,e){this.a=d
this.b=e},
kNo:function kNo(d,e,f){this.a=d
this.b=e
this.c=f},
kN8:function kN8(d,e,f){this.a=d
this.b=e
this.c=f},
kNp:function kNp(d,e){this.a=d
this.b=e},
kMh:function kMh(d){this.a=d},
kMi:function kMi(){},
kMj:function kMj(d,e,f){this.a=d
this.b=e
this.c=f},
kM5:function kM5(d,e,f){this.a=d
this.b=e
this.c=f},
kMk:function kMk(d,e){this.a=d
this.b=e},
kMl:function kMl(d,e){this.a=d
this.b=e},
kO4:function kO4(d){this.a=d},
kTJ:function kTJ(d,e){this.a=d
this.b=e},
kTy:function kTy(d,e){this.a=d
this.b=e},
kTs:function kTs(d){this.a=d},
kT3:function kT3(d,e){this.a=d
this.b=e},
kTb:function kTb(d,e,f){this.a=d
this.b=e
this.c=f},
kSi:function kSi(d){this.a=d},
kQI:function kQI(d,e){this.a=d
this.b=e},
kQi:function kQi(d,e){this.a=d
this.b=e},
kPU:function kPU(d,e,f){this.a=d
this.b=e
this.c=f},
kPj:function kPj(d,e){this.a=d
this.b=e},
kOG:function kOG(d,e){this.a=d
this.b=e},
kPk:function kPk(d,e){this.a=d
this.b=e},
kOF:function kOF(d,e){this.a=d
this.b=e},
kPl:function kPl(d,e){this.a=d
this.b=e},
kOE:function kOE(d,e){this.a=d
this.b=e},
kPm:function kPm(d,e){this.a=d
this.b=e},
kOD:function kOD(d,e){this.a=d
this.b=e},
kQY:function kQY(d,e){this.a=d
this.b=e},
kQj:function kQj(d,e){this.a=d
this.b=e},
kQk:function kQk(d,e,f){this.a=d
this.b=e
this.c=f},
kPV:function kPV(d){this.a=d},
lFu:function lFu(d){this.a=d},
lMY:function lMY(d){this.a=d},
lMX:function lMX(d,e){this.a=d
this.b=e},
lMZ:function lMZ(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lMu:function lMu(d,e){this.a=d
this.b=e},
lMv:function lMv(d){this.a=d},
lFE:function lFE(d,e,f){this.a=d
this.b=e
this.c=f},
l9o:function l9o(d){this.a=d},
l9p:function l9p(d,e,f){this.a=d
this.b=e
this.c=f},
l95:function l95(d,e,f){this.a=d
this.b=e
this.c=f},
l3n:function l3n(d){this.a=d},
l3o:function l3o(d,e){this.a=d
this.b=e},
l3p:function l3p(d){this.a=d},
l2N:function l2N(d,e){this.a=d
this.b=e},
l2M:function l2M(d){this.a=d},
l4Q:function l4Q(d){this.a=d},
l4i:function l4i(d,e){this.a=d
this.b=e},
l4h:function l4h(d,e){this.a=d
this.b=e},
l48:function l48(d,e){this.a=d
this.b=e},
l5_:function l5_(d){this.a=d},
l8P:function l8P(d){this.a=d},
l8J:function l8J(d){this.a=d},
l8t:function l8t(d){this.a=d},
l2F:function l2F(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
l2y:function l2y(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
l2n:function l2n(d,e){this.a=d
this.b=e},
l2x:function l2x(d,e,f){this.a=d
this.b=e
this.c=f},
l2b:function l2b(d,e){this.a=d
this.b=e},
l7o:function l7o(d){this.a=d},
l5w:function l5w(d,e){this.a=d
this.b=e},
l7p:function l7p(d){this.a=d},
l7r:function l7r(d){this.a=d},
l5v:function l5v(d,e){this.a=d
this.b=e},
l7s:function l7s(){},
l7t:function l7t(d){this.a=d},
l5t:function l5t(d,e){this.a=d
this.b=e},
l7u:function l7u(d){this.a=d},
l7v:function l7v(d){this.a=d},
l5s:function l5s(d,e){this.a=d
this.b=e},
l8d:function l8d(d,e){this.a=d
this.b=e},
l7w:function l7w(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
aRT:function aRT(d,e,f,g,h,i,j){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i
_.$ti=j},
c2L:function c2L(d){var _=this
_.d=$
_.c=_.a=null
_.$ti=d},
jmo:function jmo(d){this.a=d},
jmg:function jmg(d,e){this.a=d
this.b=e},
aQB:function aQB(d,e){this.c=d
this.a=e},
bVm:function bVm(){this.d=$
this.c=this.a=null},
iuN:function iuN(d){this.a=d},
iul:function iul(d){this.a=d},
itU:function itU(d,e){this.a=d
this.b=e},
ium:function ium(d){this.a=d},
itT:function itT(d,e){this.a=d
this.b=e},
iun:function iun(d){this.a=d},
itS:function itS(d,e){this.a=d
this.b=e},
loZ:function loZ(d){this.a=d},
lnX:function lnX(d){this.a=d},
lmU:function lmU(d){this.a=d},
lmV:function lmV(d,e){this.a=d
this.b=e},
lmW:function lmW(d,e){this.a=d
this.b=e},
llX:function llX(){},
llY:function llY(d){this.a=d},
lmX:function lmX(d){this.a=d},
lmY:function lmY(d,e){this.a=d
this.b=e},
lmZ:function lmZ(d){this.a=d},
llW:function llW(d){this.a=d},
ln_:function ln_(d){this.a=d},
ln0:function ln0(d,e){this.a=d
this.b=e},
llV:function llV(d,e){this.a=d
this.b=e},
ln2:function ln2(d,e){this.a=d
this.b=e},
ln3:function ln3(d,e){this.a=d
this.b=e},
llT:function llT(d){this.a=d},
llU:function llU(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
loo:function loo(){},
lgq:function lgq(){},
lie:function lie(d){this.a=d},
liJ:function liJ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
ljj:function ljj(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lj8:function lj8(d){this.a=d},
lj9:function lj9(d,e){this.a=d
this.b=e},
lhP:function lhP(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lif:function lif(d){this.a=d},
lig:function lig(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
ll5:function ll5(d,e,f){this.a=d
this.b=e
this.c=f},
lkN:function lkN(d){this.a=d},
lkO:function lkO(d){this.a=d},
lgJ:function lgJ(d,e){this.a=d
this.b=e},
GF:function GF(d,e){this.c=d
this.a=e},
bhV:function bhV(d,e){this.c=d
this.a=e},
jsY:function jsY(d){this.a=d},
dz3:function dz3(d,e,f){this.e=d
this.c=e
this.a=f},
dOM:function dOM(d,e,f,g){var _=this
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
c_5:function c_5(d,e,f){this.c=d
this.d=e
this.a=f},
cb_:function cb_(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
UD:function UD(d,e,f){this.c=d
this.d=e
this.a=f},
k7Z:function k7Z(d){this.a=d},
edI:function edI(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lvB:function lvB(){},
djf:function djf(d,e,f){this.c=d
this.d=e
this.a=f},
ifR:function ifR(d){this.a=d},
bn5:function bn5(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
lBv:function lBv(){},
lBe:function lBe(d){this.a=d},
lAp:function lAp(d){this.a=d},
lAq:function lAq(d){this.a=d},
lAr:function lAr(d){this.a=d},
lBV:function lBV(d,e){this.a=d
this.b=e},
lzU:function lzU(d){this.a=d},
lz0:function lz0(d){this.a=d},
lz2:function lz2(d){this.a=d},
lz1:function lz1(d){this.a=d},
GR:function GR(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.a=i},
dV3:function dV3(d){this.d=d
this.c=this.a=null},
k6X:function k6X(d){this.a=d},
e3h:function e3h(d){this.a=d},
aPP:function aPP(d,e){this.d=d
this.a=e},
bMc:function bMc(d,e){this.c=d
this.a=e},
e38:function e38(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
ks_:function ks_(d){this.a=d},
krZ:function krZ(d,e){this.a=d
this.b=e},
krY:function krY(d){this.a=d},
krX:function krX(d){this.a=d},
cfm:function cfm(d,e){this.c=d
this.a=e},
ehI:function ehI(){},
ehJ:function ehJ(){},
fjN(d,e,f,g,h,i,j){return new E.Rp(g,j,d,i,!0,e,f,null,null,h,null)},
nAW(d){return B.a([d.e,d.f,d.c],y.d)}},I,E,K,Ax,Ay,A6,D,O,Az,L,AA,P,A_,AB,G,AC,AD,Q,A7,AE,A8,A0,AF,AG,AH,A9,AI,AJ,AK,R,W,U,AL,AM,AN,AO,AP,X,Aa,AQ,AR,N,F,AS,M,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,B3,Ab,A1,B4,B5,B6,B7,B8,A2,Ac,A3,B9,Ad,Y,Ba,Bb,Bc
J=c[1]
B=c[0]
C=c[2]
Ae=c[1008]
Af=c[1010]
Ag=c[1011]
Ah=c[1012]
Ai=c[1013]
Aj=c[547]
Ak=c[1022]
Z=c[362]
H=c[352]
Al=c[1072]
A4=c[1021]
Am=c[1029]
V=c[1026]
An=c[1032]
Ao=c[1027]
Ap=c[1018]
Aq=c[1033]
Ar=c[399]
A5=c[776]
As=c[1024]
At=c[1043]
Au=c[1035]
S=c[351]
Av=c[984]
T=c[410]
Aw=c[726]
A=a.updateHolder(c[41],A)
I=c[1071]
E=c[67]
K=c[768]
Ax=c[897]
Ay=c[1073]
A6=c[345]
D=c[240]
O=c[230]
Az=c[176]
L=c[948]
AA=c[321]
P=c[186]
A_=c[273]
AB=c[212]
G=c[945]
AC=c[343]
AD=c[447]
Q=c[211]
A7=c[951]
AE=c[950]
A8=c[170]
A0=c[203]
AF=c[980]
AG=c[977]
AH=c[978]
A9=c[979]
AI=c[736]
AJ=c[956]
AK=c[346]
R=c[338]
W=c[326]
U=c[363]
AL=c[446]
AM=c[976]
AN=c[954]
AO=c[1001]
AP=c[250]
X=c[252]
Aa=c[301]
AQ=c[968]
AR=c[202]
N=c[355]
F=c[350]
AS=c[263]
M=c[372]
AT=c[228]
AU=c[972]
AV=c[973]
AW=c[222]
AX=c[1044]
AY=c[201]
AZ=c[965]
B_=c[308]
B0=c[989]
B1=c[981]
B2=c[982]
B3=c[994]
Ab=c[261]
A1=c[598]
B4=c[987]
B5=c[254]
B6=c[627]
B7=c[846]
B8=c[996]
A2=c[997]
Ac=c[1000]
A3=c[998]
B9=c[999]
Ad=c[210]
Y=c[604]
Ba=c[158]
Bb=c[1003]
Bc=c[167]
A.bUR.prototype={
p(){return new A.bV7()}}
A.bV7.prototype={
gee(){var x,w,v=this.d
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.b,w)
v=this.d=new F.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
giW(){var x,w,v=this.e
if(v===$){x=this.a.c.a.c
w=x.b.b
w=D.aX(x.as.b.c,w)
v=this.e=new F.cA(new B.dD(w,C.cK,C.bF),$.a3())}return v},
m(){var x=this.gee(),w=$.a3()
x.k1$=w
x.id$=0
x=this.giW()
x.k1$=w
x.id$=0
this.R()},
ceB(){var x,w=this,v=null,u=w.a
if(u.c.a.c.jO(u.d).length===0)return E.a3b(C.aE,Ap.wO,v,B.d(new D.e(w.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),v)
u=w.c
u.toString
x=E.d4(u)
if(x==null)x=$.d2()
u=w.a
return new O.qY(u.c.a.c,u.d,new A.imw(x),new A.imx(w),L.lf,v)},
ceC(){return new AR.tm(new A.in5(this),new A.in6(this),null)},
cf(){var x=0,w=B.aq(y.H),v=this
var $async$cf=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cK(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fi(null)
return B.ao(null,w)}})
return B.ap($async$cf,w)},
h(d){return new B.bu(new A.is9(this,d),null,this.a.c.a.c,null)}}
A.aRD.prototype={
h(d){return new B.n(C.dA,this.c,null)}}
A.ddY.prototype={
h(d){var x,w,v=null,u=E.d4(d)
if(u==null)u=$.d2()
x=this.c
w=this.d
return F.B(B.a([F.R(new B.a4(!0,B.d(x,v,v,v,v,v,v,v,v,v,u.b.f.u(u.a.r),v,v,v,v,v),v),1),E.mKO(!0,v,v,new A.i0h(this),x,new R.eD(C.q.cs(w,60),C.q.a6(w,60),0))],y.p),C.h,v,C.b,C.j,12,v,v)}}
A.doK.prototype={
aJ(d){var x=new A.c5Q(0,null,null,new B.be(),B.aS())
x.aI()
return x}}
A.TW.prototype={}
A.c5Q.prototype={
eT(d){if(!(d.b instanceof A.TW))d.b=new A.TW(null,null,C.M)},
aub(d){return C.d.aM(this.hy(),0,new A.jPX(d))},
b2(d){return C.d.aM(this.hy(),0,new A.jQ1(d))},
aT(d){return C.d.aM(this.hy(),0,new A.jQ_(d))},
aR(d){return this.aub(new A.jQ0(d))},
aW(d){return this.aub(new A.jPZ(d))},
ce(d){var x=d.b
return d.aF(new B.D(x,this.aub(new A.jPY(B.dl(null,x)))))},
bB(){var x,w,v,u,t,s,r,q,p=this,o=y.g,n=o.a(B.O.prototype.ga5.call(p)).b,m=p.hy()
for(x=H.a_(m,0,y.x),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=y.L,t=0;v.B();){s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.X())
r=s.b
r.bn(new B.E(n,n,s.a===m.length-1?Math.max(0,o.a(B.O.prototype.ga5.call(p)).c-t):0,1/0),!0)
q=r.b
q.toString
u.a(q).a=new B.q(0,t)
q=r.fy
t+=(q==null?B.M(B.cr("RenderBox was not laid out: "+B.b_(r).N(0)+"#"+B.d8(r))):q).b}p.fy=o.a(B.O.prototype.ga5.call(p)).aF(new B.D(n,t))},
cN(d,e){return this.hY(d,e)},
M(d,e){return this.hM(d,e)}}
A.aRT.prototype={
p(){return new A.c2L(this.$ti.l("c2L<1>"))}}
A.c2L.prototype={
h(d){var x,w,v,u,t,s,r=this,q=r.a.c,p=r.$ti,o=B.a([],p.l("o<XI<1>>"))
for(x=r.a.d,w=x.length,v=p.l("XI<1>"),u=0;u<w;++u){t=x[u]
o.push(new E.XI(t,r.a.e.$1(t),v))}s=r.d
if(s===$)s=r.d=r.a.f
return B.h(B.a([E.n7i(s,new A.jmo(r),o,q,p.c)],y.p),C.k,null,C.b,C.f,24,C.c)}}
A.aQB.prototype={
p(){return new A.bVm()}}
A.bVm.prototype={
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
h(d){return new B.bu(new A.iuN(this),null,this.gcc(),null)}}
A.GF.prototype={
h(d){return B.bd(B.Q(B.bs(this.c,B8.KD),null,null),24,null)}}
A.bhV.prototype={
h(d){var x,w,v,u,t=null,s=E.d4(d)
if(s==null)s=$.d2()
x=C.q.a6(C.d.ey(G.bl,new A.jsY(this)),3)
w=B.b3(x===0?999:1.5)
v=x===2
u=new B.ac(new B.ah(s.a.e,t,t,w,t,t,t,C.V),C.R,B.bd(t,v?7:8,t),t)
return B.bd(B.Q(v?A6.ng(0.785398,u):u,t,t),14,t)}}
A.dz3.prototype={
aJ(d){var x=new A.dOM(this.e,null,new B.be(),B.aS())
x.aI()
x.sbr(null)
return x},
aY(d,e){var x=this.e
e.sczH(x)
return x}}
A.dOM.prototype={
sczH(d){if(d===this.A)return
this.A=d
this.af()},
i9(d){return this.gL().b/2+this.A},
hg(d,e){return this.a_(C.aD,d,this.gc2()).b/2+this.A}}
A.c_5.prototype={
h(d){var x,w,v,u,t=null,s=E.d4(d)
if(s==null)s=$.d2()
x=this.c
w=x?K.BM:K.qL
v=x?A1.fF:C.m
u=x?K.td:t
x=x?K.td:t
x=E.a38(w,v,s.a,s.c,t,x).cqb(0,0)
return E.fN(t,!1,B.bd(t,this.d,t),t,w,x,999,!1,v,u)}}
A.cb_.prototype={
h(d){var x=null
return A.fjN(x,x,x,this.c,this.e,x,this.d)}}
A.UD.prototype={
x7(d){var x=d?this.a:null
return new B.aJ(new A.k7Z(this),x)},
x6(){return this.x7(!0)},
h(d){var x=null
return B.h(B.a([E.bB5(B.d(this.c,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!1),this.x7(!1)],y.p),C.k,x,C.b,C.j,0,C.c)}}
A.edI.prototype={
h(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7=null,a8=E.d4(a9)
if(a8==null)a8=$.d2()
x=a8.a
w=$.du()
v=B.U(B.am(w),B.au(w),B.aF(w)+(1-B.b7(w)),0,0,0,0)
u=this.d
t=C.d.aM(u,0,new A.lvB())
s=t<=0?60:C.i.a3(R.Sm(1,!0,t/60,0,0,2).d*60)
r=this.c
q=a8.b.z
p=x.w
o=B.d(r.aZ(s),a7,a7,a7,a7,a7,a7,a7,a7,a7,q.cF(p,Z.a4),a7,a7,a7,a7,a7)
n=y.p
m=B.a([],n)
for(u=H.a_(u,0,y.bL),l=J.P(u.a),u=u.b,k=new H.a0(l,u),j=y.O,i=this.e,h=x.r,g=r.a===G.ao,f=w.a,e=w.b,w=w.c;k.B();){d=k.c
d=d>=0?new B.v(u+d,l.gF()):B.M(B.X())
a0=d.a
a1=d.b
d=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
d=r.gct()[B.b7(d)-1]
a2=r.aZ(a1)
a3=""+a0
a4=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
a4=a4.a===f&&a4.b===e&&a4.c===w
if(i){a5=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
a5=(g?G.ci[B.b7(a5)-1]:r.gct()[B.b7(a5)-1])[0]}else{a5=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
a5=g?G.ci[B.b7(a5)-1]:r.gct()[B.b7(a5)-1]}a6=B.U(B.am(v),B.au(v),B.aF(v)+a0,0,0,0,0)
a3=B.h(B.a([new F.bo(1,C.a8,new A.djf(a1/s,a4,new H.aw("today-day-slot-"+a3,j)),a7),new B.N(a5,a7,q.u(a6.a===f&&a6.b===e&&a6.c===w?h:p),a7,a7,a7,a7,a7,a7,a7,1,a7,a7,a7,a7,a7,new H.aw("today-day-label-"+a3,j))],n),C.h,a7,C.b,C.j,8,C.c)
m.push(new F.bo(1,C.a8,new B.df(new B.h4(a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,d+", "+a2,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,a7,C.o,a7,a7,a7,a7),!1,!1,a7,!0,!1,a3,a7),a7))}return E.fh4(B.h(B.a([o,F.R(F.B(m,C.k,A2.Ap,C.b,C.j,0,a7,a7),1)],n),C.k,a7,C.b,C.j,4,C.c),L.iS)}}
A.djf.prototype={
h(d){var x=null
return B.Q(new B.u(14,x,new H.a6(new A.ifR(this),x),x),x,x)}}
A.bn5.prototype={
gfq(){var x=this.d
return x===$?this.d=Az.Af(new A.lBv()):x},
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
return B.ae(E.emb(new A.lBe(r),p,!1,y.y),$async$cK)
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
bA(d){return this.bjH(d)},
bjH(d){var x=0,w=B.aq(y.H),v,u=this,t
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
dz(d){return this.cCJ(d)},
cCJ(d){var x=0,w=B.aq(y.H),v=this,u,t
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
hz(){var x=this,w=null,v=x.a.c,u=!1
if(v.f)if(!x.r)if(v.r===G.dd){v=v.as
v=(v==null?w:v.ghZ())===!0&&x.a.c.jH()}else v=u
else v=u
else v=u
if(v){AB.wP()
v=x.gfq()
u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.c)
if(v==null)v=u
E.mB8(v,B.d(new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),w,w)}},
eo(){var x=0,w=B.aq(y.H),v=this,u
var $async$eo=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bA(G.bk),$async$eo)
case 2:if(v.c!=null&&v.a.c.r===G.bk){u=v.a.c
u.fg(G.bk)
u.CW=0
u.W()}return B.ao(null,w)}})
return B.ap($async$eo,w)},
ic(){var x,w,v,u,t,s,r,q,p=this,o=null,n=p.a.c
if(!n.f||p.r||n.CW!=null)return
x=p.c
x.toString
n=n.b.b
w=new D.e(n).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
n=new D.e(n).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=0;u<4;++u){t=G.bK[u]
s=new D.e(p.a.c.b.b)
r=t.a
v.push(new E.Nc([s.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),s.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),s.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),s.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][r],new A.lBV(p,t),C.ap,o,new B.c1(A4.r8[r],o,o,o,o,o,o,o,o,o,o,o,o,o)))}v.push(new E.Nc(new D.e(p.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),A.l4G(p),C.ap,o,T.ed))
v.push(new E.Nc(new D.e(p.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p.gis(),C.ap,o,B2.BN))
s=p.a.c
if(s.as!=null){s=new D.e(s.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
r=p.c
r.toString
q=P.eC()
v.push(new E.Nc(s,p.gij(),C.ap,A_.io(r,new B.cF(C.cX,!P.eC(),!1,!1,q,C.aO),!0),I.dwZ))}E.ema(x,v,n,w)},
giM(){var x,w,v,u=this,t=null,s="Commands",r=u.c
r.toString
r=B.a2(r,C.ab,y.w).w
x=u.glc()
w=u.a
if(r.a.a<600){r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
r=E.Rq(E.yY(B.b2(Y.fW,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,r),r)}else{r=new D.e(w.c.b.b).j(s,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=P.eC()
v=r+"  "+A_.io(w,new B.cF(C.f9,!P.eC(),!1,!1,v,C.aO),!0)
v=E.Rq(E.yY(B.b2(AE.qN,t,t,t,t,t,t,t,t,t,t,t,t,t),x,!1,t,v),v)
r=v}return r},
kc(d){var x,w,v,u,t=null,s=this.a.c
switch(s.y.a){case 1:s=d.$0()
break
case 2:x=s.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
v=this.c
v.toString
w=E.a3b(B.a([E.ks(B.d(R.T(v).gi0(),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),B1.uU,!1,t,s.ge_())],y.p),I.dxd,x,w,K.qM)
s=w
break
case 0:s=new D.e(s.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
x=B.a([],y.p)
for(u=0;u<4;++u)x.push(I.cwU)
s=B.J(t,t,t,B.h(x,C.k,t,C.b,C.j,8,C.c),!1,t,t,t,t,t,!1,t,!1,t,t,t,t,t,t,t,t,t,t,t,t,t,s,t,t,!0,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t,C.o,t)
break
default:s=t}return s},
h(d){return new B.bu(new A.lzU(this),null,this.a.c,null)}}
A.GR.prototype={
p(){return new A.dV3(new B.fm(0,!0,null,null,null,B.a([],y.F),$.a3()))}}
A.dV3.prototype={
m(){this.d.m()
this.R()},
h(d){var x,w,v,u,t=this,s=null,r=B.a2(d,C.ab,y.w).w.a.a<600?16:24,q=new A.k6X(t),p=t.a,o=p.f
p=p.c
if(o){o=t.d
x=E.n7k(F.a5(q.$1(p),C.n,o,C.u,s,s,new B.K(r,r,r,96),s,s,s,!1,C.x),o)}else x=new B.n(new B.K(r,r,r,0),q.$1(p),s)
p=t.a.d
o=y.p
w=B.a([],o)
v=t.a.d
if(v!=null)w.push(v)
w.push(F.R(x,1))
u=t.a.e
if(u!=null)w.push(new R.on(s,B.h(B.a([I.ayT,new B.n(new B.K(r,12,r,12),q.$1(u),s)],o),C.k,s,C.b,C.j,0,C.c),s))
return H.eu(!0,B.h(w,C.k,s,C.b,C.j,0,C.c),!0,!1,C.G,!0,p==null)}}
A.e3h.prototype={
h(d){var x=null,w=E.d4(d)
if(w==null)w=$.d2()
return B.J(x,x,x,F.B(B.a([E.fN(x,!1,B.bd(B.Q(B.b2(AZ.qO,x,x,w.a.r,x,x,x,x,x,x,x,18,x,x),x,x),36,x),x,K.l5,x,999,!1,A1.fF,x),new F.at(1,C.T,B.d("Stint",x,x,x,x,x,x,x,x,x,w.b.d,x,x,x,x,x),x)],y.p),C.h,x,C.b,C.j,12,x,x),!1,x,x,x,x,x,!0,x,!1,x,x,!0,x,x,x,x,x,x,x,x,x,x,"Stint",x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x)}}
A.aPP.prototype={
h(d){return new B.a4(!0,E.mKC(A.ofl(this.d),null,36,null),null)}}
A.bMc.prototype={
p(){return new A.e38(new B.ak(null,y.t))}}
A.e38.prototype={
gfG(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oY()
w=O.uN(x,v.a.c,$.nHn())
w.dn()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfG().m()
this.R()},
h(d){return new B.bu(new A.ks_(this),null,this.gfG().b,null)}}
A.cfm.prototype={
p(){var x=null,w=y.D
return new A.bn5(new F.cA(M.bu,$.a3()),new B.ak(x,y.j),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w),new B.ak(x,w))}}
A.ehI.prototype={
aU(d){var x,w,v
this.dK(d)
x=this.a0$
for(w=y.L;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ae$}},
au(){var x,w,v
this.dL()
x=this.a0$
for(w=y.L;x!=null;){x.au()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.ehJ.prototype={}
var z=a.updateTypes(["~(k7)","XF()","a37(c)","r(r)","y(h5)","ex(c,E)","a6()","~(eD?)","~()","bI<~>()","kj<m>(c,E)","XH<~>(b(c))","GR(c)","a6(c,b?)","b12()","co(c,x)","a39(c,Y<x>)","XE(c,cq)","Bp<~>(fD)","arN(c,+comment,opensDay,position(+at,id,person,status,task,text(aW,m,m,dZ?,m,+(m,m,m,m)),y,jb))","fj(c)","~(en)","~(em)","hr(c,E)","hr(c)","ho(c,b?)","~(ep)","aQB(c)","~(eQ)","m(eg)","~(eg)","m(r,fq)","b8(c,cA,~()?)","UD(c,iD<aW>)","qF(c)","qF(c,E)","ki<a8?>(c,b?)","a3c(b)","arM(c,b?)","b15(c,cq)"])
A.imw.prototype={
$2(d,e){var x=null,w=this.a
return B.d(e,x,x,x,x,x,x,x,x,x,w.b.z.u(w.a.w),C.a1,x,x,x,x)},
$S:58}
A.imx.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aX(t[5],u)
x=t[2]
w=x==="maya"?N.cw:N.fa
x=v.d0(x)
v=t[0]
return E.nRF(null,e.c,x,w,t[3],u,v)},
$S:z+19}
A.in5.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mn(x.d,d)},
$S:1}
A.in6.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a,s=t.a.c.a.c.b.b
return F.B(B.a([F.R(E.Nh(C.ap,!1,e,!0,x,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,x,x,!1,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x),1),E.yY(Av.pV,f,!1,x,new D.e(t.a.c.a.c.b.b).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"))],y.p),C.co,x,C.b,C.j,8,x,x)},
$S:z+32}
A.is9.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bu(new A.irx(x,v,this.b),null,v,null)},
$S:11}
A.irx.prototype={
$2(b1,b2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Task details",g="\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629",f="Estimate (minutes)",e="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",d="Sch\xe4tzung (Minuten)",a0="Priority",a1="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",a2="Priorit\xe4t",a3=this.a,a4=this.b,a5=a3.a.c.a.c.jO(a4.b.a),a6=a3.a.c.a.c.x===G.h7,a7=B.a2(b1,C.ab,y.w).w,a8=a4.b,a9=a4.c?a4.js(new D.e(a3.a.c.a.c.b.b)):C.dI,b0=B.d(new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)
b0=E.b0N(C.aE,E.yY(Aq.Fw,a3.git(),!1,i,R.T(b1).gdB()),b0)
if(a6)a7=a3.ceC()
else{a7=a7.a.a<600?1/0:i
x=a3.a.c.c
x.toString
w=P.eC()
w=A_.io(x,new B.cF(C.cX,!P.eC(),!1,!1,w,C.aO),!0)
x=a4.ghZ()?a3.a.c.gij():i
w=new B.a7(C.aK,i,i,new B.u(a7,i,E.Rq(E.Be(!1,B.d(new D.e(a3.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),As.p4,!1,i,x),w),i),i)
a7=w}x=new D.e(a3.a.c.a.c.b.b).j(h,g,"\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe")
w=B.S(this.c,C.z)
w=w==null?i:w.gT()
w=(w==null?C.w:w).a1(1)
v=a3.a.c.a.c
u=v.x
v=v.b.b
t=y.p
v=B.a([E.mKM(w>1.4,new A.ire(a3),u.a,x,B.a([B.d(new D.e(v).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),B.d(new D.e(v).pW(a5.length),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i)],t))],t)
if(a6)v.push(a3.ceB())
else{x=E.cDF(i,B.d(a8.a,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,i)
w=new D.e(a3.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
w=E.Nh(C.ap,!1,a3.gee(),!0,a9.v(0,"title"),i,i,i,i,i,w,i,1,i,!1,new A.irf(a3,a4),i,i,i,!1,i,i,i,i,i)
u=new D.e(a3.a.c.a.c.b.b).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
u=E.Nh(C.ap,!1,a3.giW(),!0,i,i,i,i,i,i,u,i,7,3,!1,new A.irg(a3,a4),i,i,i,!1,i,i,i,i,i)
s=new D.e(a3.a.c.a.c.b.b).j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum")
r=B.U(2020,1,1,0,0,0,0)
q=B.U(2040,12,31,0,0,0,0)
q=E.n70(a9.v(0,"due"),r,s,q,a4.gqV(),a8.f)
s=new D.e(a3.a.c.a.c.b.b).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d)
r=a9.v(0,"estimate")
p=C.q.H(a8.r,5,480)
o=a3.a.c.a.c.b.b
p=E.n7d(r,s,480,5,new A.irh(a4,a8),new D.e(o).j(f,e,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",d),5,p)
s=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
o=new D.e(o).j(a0,a1,"\u512a\u5148\u5ea6",a2)
r=B.a([],y.i)
for(n=y.W,m=0;m<3;++m){l=L.jc[m]
k=new D.e(a3.a.c.a.c.b.b)
r.push(new E.HI(l,[k.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),k.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),k.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][l.a],i,n))}s=E.DS(E.n7m(new A.iri(a4,a8),r,o,a8.w,y.J),i,!0,i,i,i,s,!1,!1)
r=new D.e(a3.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels")
o=B.a([],t)
for(n=a8.x.a,m=0;m<3;++m){j=G.hU[m]
k=new D.e(a3.a.c.a.c.b.b)
o.push(new E.bAK(new B.N([k.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),k.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),k.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][j.a],i,i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,n.k(0,j),new A.irj(a4,j),i,i))}r=E.DS(new B.a7(C.F,i,i,Aa.i4(o,M.au,8,8),i),i,!0,i,i,i,r,!1,!1)
o=a3.a.c.a.c.b.b
n=a8.z
o=B.a([new A.aRD(E.n6W(!1,B.d(new D.e(o).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.io2(a4,a8),a8.y),i),new A.aRD(E.n7p(B.d(new D.e(o).j("Reminder","\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc","Erinnerung"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),new A.io3(a4,a8),n),i)],t)
if(n)o.push(new A.aRD(new A.ddY(new D.e(a3.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),a8.Q,new A.io4(a4),i),i))
C.d.D(v,B.a([new B.a7(C.F,i,i,x,i),w,u,new H.a6(new A.io5(a3,a8,a9,a4),i),q,new B.a7(C.F,i,i,new B.u(220,i,p,i),i),s,r,E.b0T(o,i)],t))}return F.pY(!1,new A.GR(B.h(v,C.k,i,C.b,C.j,24,C.c),b0,a7,!0,720,i),new A.io6(a3),y.X)},
$S:z+36}
A.io6.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.ire.prototype={
$1(d){var x=this.a.a.c.a.c
x.x=B4.ly[d]
x.W()
return null},
$S:2}
A.irf.prototype={
$1(d){return this.b.pi(d,this.a.a.c.a.c.b.b)},
$S:1}
A.irg.prototype={
$1(d){return this.b.pd(d,this.a.a.c.a.c.b.b)},
$S:1}
A.io5.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=e.b
if(k>=560){x=B.S(d,C.z)
x=x==null?l:x.gT()
w=(x==null?C.w:x).a1(1)<1.5}else w=!1
if(w)k=(k-16)/2
x=m.a
v=new D.e(x.a.c.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
u=m.b
t=m.c
s=t.v(0,"project")
r=y.s
q=B.a([],r)
for(p=0;p<3;++p)q.push(G.bl[p].a)
o=m.d
n=y.N
q=E.mKE(x.a.c.a.c.gl0(),s,l,v,new A.inD(o,u),q,u.d,n)
v=x.a.c.a.c.b.b
s=new D.e(v).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
v=new D.e(v).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
t=t.v(0,"assignee")
r=B.a([],r)
for(p=0;p<5;++p)r.push(G.bT[p].a)
return F.bf(M.K,B.a([new B.u(k,l,q,l),new B.u(k,l,E.mKE(x.a.c.a.c.gkZ(),t,v,s,new A.inE(o,u),r,u.e,n),l)],y.p),M.au,C.y,M.K,24,16,l)},
$S:z+5}
A.inD.prototype={
$1(d){var x=this.a
x.b=this.b.oV(d)
x.W()
return null},
$S:1}
A.inE.prototype={
$1(d){var x=this.a
x.b=this.b.oS(d)
x.W()
return null},
$S:1}
A.irh.prototype={
$1(d){var x
if(d!=null){x=this.a
x.b=this.b.oT(C.i.a3(d))
x.W()}},
$S:92}
A.iri.prototype={
$1(d){var x=this.a
x.b=this.b.oU(d)
x.W()
return null},
$S:z+26}
A.irj.prototype={
$1(d){return this.a.nS(this.b)},
$S:3}
A.io2.prototype={
$1(d){var x=this.a
x.b=this.b.ns(d===!0)
x.W()
return null},
$S:25}
A.io3.prototype={
$1(d){var x=this.a
x.b=this.b.nJ(d)
x.W()
return null},
$S:3}
A.io4.prototype={
$1(d){var x=this.a
x.b=x.b.oW(d)
x.W()
return null},
$S:2}
A.i0h.prototype={
$1(d){if(d!=null)this.a.e.$1(d.a*60+d.b)},
$S:z+7}
A.jW4.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:4}
A.jPX.prototype={
$2(d,e){return d+this.a.$1(e)},
$S:28}
A.jQ1.prototype={
$2(d,e){return Math.max(d,e.a_(C.aZ,this.a,e.gb5()))},
$S:28}
A.jQ_.prototype={
$2(d,e){return Math.max(d,e.a_(C.aw,this.a,e.gaC()))},
$S:28}
A.jQ0.prototype={
$1(d){return d.a_(C.bc,this.a,d.gbg())},
$S:30}
A.jPZ.prototype={
$1(d){return d.a_(C.ba,this.a,d.gbc())},
$S:30}
A.jPY.prototype={
$1(d){return d.a_(C.aD,this.a,d.gc2()).b},
$S:30}
A.kYO.prototype={
$1(d){var x=this.a.f.gba()
return x==null?null:x.iQ()},
$S:90}
A.kYN.prototype={
$1(d){return A6.Ae(new A.kYE(this.a),C.ac,null,C.ac,y.H)},
$S:z+18}
A.kYE.prototype={
$3(d,e,f){var x=this.a
return new B.bu(new A.kYq(x),null,x.a.c,null)},
$S:271}
A.kYq.prototype={
$2(d,e){return new H.a6(new A.kYc(this.a),null)},
$S:z+13}
A.kYc.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.wk(new A.kXl(w,x),new A.kXn(),new A.kXo(w),new A.kXp(w,x),462,new A.kXq(w),v,null,y.N)},
$S:z+10}
A.kXq.prototype={
$1(d){if(d==null)this.a.a.c.fi(null)},
$S:62}
A.kXp.prototype={
$1(d){var x=this.a,w=x.gfq(),v=this.b
return w.rZ(v?F.B(B.a([F.R(A.nmR(x),1),I.cwD],y.p),C.k,null,C.b,C.j,0,null,null):A.nmR(x),v)},
$S:7}
A.kXn.prototype={
$1(d){return E.mKG(d,null,y.H)},
$S:z+11}
A.kXl.prototype={
$2(d,e){var x=this.a
return x.gfq().rP(new H.a6(new A.kWT(e,x),null),this.b)},
$S:87}
A.kWT.prototype={
$2(d,e){var x
if(e.b<96)x=C.an
else{x=this.a
x=new A.bUR(this.b,x,new H.aw(x,y.O))}return x},
$S:10}
A.kXo.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.b0N(C.aE,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.es&&u.gjx().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return new A.GR(A.obK(AS.pG(E.a3b(C.aE,Ae.KE,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x,w),!1,!1,!1,u)),t,w,!1,1136,w)},
$S:z+12}
A.kSA.prototype={
$0(){return A.nmG(this.a)},
$S:0}
A.kTX.prototype={
$1(d){return d.lk()},
$S:z+0}
A.kVc.prototype={
$2(d,e){var x=null
return E.cDF(Al.a8P,B.d(d,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kVh(e),!0,x)},
$S:282}
A.kVh.prototype={
$1(d){return this.a.$0()},
$S:3}
A.kVU.prototype={
$1(d){var x=this.a.a.c
new A.kUz(d).$1(x.c)
x.W()
return null},
$S:1}
A.kUz.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.kVV.prototype={
$0(){return this.a.a.c.pk()},
$S:0}
A.kVW.prototype={
$0(){var x=this.a.a.c
new A.kUy().$1(x.c)
x.W()
return null},
$S:0}
A.kUy.prototype={
$1(d){return d.a=L.fo},
$S:z+0}
A.kVX.prototype={
$0(){var x=this.a.a.c
new A.kUw(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kUw.prototype={
$1(d){return d.d=d.d.e3(B.cs([this.a],y.X))},
$S:z+0}
A.kVY.prototype={
$0(){var x=this.a.a.c
new A.kUv(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.kUv.prototype={
$1(d){return d.e=d.e.e3(B.cs([this.a],y.X))},
$S:z+0}
A.kVZ.prototype={
$0(){return this.a},
$S:z+14}
A.kW_.prototype={
$2(d,e){var x=this.a,w=x[e]
return new H.co(A.o4A(this.b,w,e<x.length-1),new H.aw("task-frame-row-"+w.a,y.O))},
$S:z+15}
A.kMX.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=new D.e(p.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"),n=B.a([],y.r)
for(x=J.P(e),w=this.b,v=y.N,u=y.v;x.B();){t=x.gF()
s=p.a.c
r=B.ml(v)
r.D(0,s.d)
if(new S.lO(r,u).gag(0)===0){t=w[t]
n.push(new X.cT(t.a,q,t.c,q,q,q,q,q,!1,!1))}else n.push(w[t])}return E.fii(new A.kMT(p),n,o)},
$S:z+16}
A.kMT.prototype={
$2(d,e){return E.yY(A5.nK,e.e,!1,null,new D.e(this.a.a.c.b.b).j("More","\u0627\u0644\u0645\u0632\u064a\u062f","\u305d\u306e\u4ed6","Mehr"))},
$S:z+17}
A.kNn.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mG(v.a):x.dz(v)},
$S:0}
A.kNo.prototype={
$0(){var x=this.a,w=this.b
return A.blp(x,w,new A.kN8(x,w,this.c))},
$S:0}
A.kN8.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c.y)},
$S:0}
A.kNp.prototype={
$0(){return A.nmv(this.a,this.b)},
$S:0}
A.kMh.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+4}
A.kMi.prototype={
$1(d){return d.y},
$S:z+4}
A.kMj.prototype={
$0(){var x=this.a,w=this.b
return A.blp(x,w,new A.kM5(x,w,this.c))},
$S:0}
A.kM5.prototype={
$0(){return this.a.a.c.iU(this.b,!this.c)},
$S:0}
A.kMk.prototype={
$0(){return A.e8m(this.a,this.b)},
$S:0}
A.kMl.prototype={
$0(){return A.nmv(this.a,this.b)},
$S:0}
A.kO4.prototype={
$2(d,e){var x=this.a
return E.Rq(E.yY(A5.nK,e.e,!1,null,x),x)},
$S:z+39}
A.kTJ.prototype={
$0(){var x=null,w=this.a,v=w.a.c.p0(this.b),u=w.gfq(),t=w.c
t.toString
u=$.aE.CW$.x.v(0,u.b)
if(u==null)u=t
t=w.a.c.b.b
E.mB8(u,B.d(new D.e(t).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),B.d(new D.e(t).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kTy(w,v))},
$S:0}
A.kTy.prototype={
$0(){var x=this.a.a.c,w=x.a
w.pg(this.b)
x.z=w.giY()
x.W()
return null},
$S:0}
A.kTs.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=G.bl[w]
t.push(new E.XF(new B.N(D.aX(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,new A.GF(new A.bhV(v.a,u),u),u,new A.kT3(d,v),!1,u))}return B.h(t,C.k,u,C.b,C.f,0,C.c)},
$S:193}
A.kT3.prototype={
$0(){B.aC(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.kTb.prototype={
$0(){return this.a.a.c.oR(this.b,this.c)},
$S:0}
A.kSi.prototype={
$0(){return A.kOu(this.a)},
$S:8}
A.kQI.prototype={
$1(d){return new AP.fj(new A.kQi(this.a,this.b),null)},
$S:z+20}
A.kQi.prototype={
$2(d,e){return B.h(B.a([new H.a6(new A.kPU(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.f,24,C.c)},
$S:126}
A.kPU.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
if(B.a2(d,C.ab,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?k:x.gT()
w=e.b/(x==null?C.w:x).a1(1)>=350}else w=!1
v=e.b
if(w)v=(v-24)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.Z)
for(q=y.Y,p=0;p<3;++p){o=L.j3[p]
n=new D.e(x.a.c.b.b)
r.push(new E.Bf(o,[n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],q))}q=this.c
s=E.fjx(r,u,new A.kPj(t,q),s,y.A)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.Q)
for(m=y.V,p=0;p<3;++p){o=L.j9[p]
l=new D.e(x.a.c.b.b)
n.push(new E.Bf(o,[l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],m))}u=E.fjx(n,u,new A.kPk(t,q),r,y.B)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(G.bl[p].a)
r=A.np7(x.a.c.gl0(),r,new A.kPl(t,q),m,t.c)
m=new D.e(x.a.c.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(G.bT[p].a)
return F.bf(M.K,B.a([new B.u(v,k,s,k),new B.u(v,k,u,k),new B.u(v,k,r,k),new B.u(v,k,A.np7(x.a.c.gkZ(),m,new A.kPm(t,q),n,t.d),k)],y.p),M.au,C.y,M.K,16,24,k)},
$S:z+5}
A.kPj.prototype={
$1(d){return this.b.$1(new A.kOG(this.a,d))},
$S:z+21}
A.kOG.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.kPk.prototype={
$1(d){return this.b.$1(new A.kOF(this.a,d))},
$S:z+22}
A.kOF.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.kPl.prototype={
$1(d){return this.b.$1(new A.kOE(this.a,d))},
$S:19}
A.kOE.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.kPm.prototype={
$1(d){return this.b.$1(new A.kOD(this.a,d))},
$S:19}
A.kOD.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.kQY.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.Rn(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.kQj(w,d)),E.Be(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.kQk(this.a,w,d))],y.p)},
$S:214}
A.kQj.prototype={
$0(){A.nmG(this.a)
this.b.$0()},
$S:0}
A.kQk.prototype={
$0(){var x=this.b.a.c
new A.kPV(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.kPV.prototype={
$1(d){var x=this.a
d.a=x.a
d.b=x.b
d.d=x.c
d.e=x.d},
$S:z+0}
A.lFu.prototype={
$2(d,e){var x=null
return F.a5(new B.t(new B.E(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+23}
A.lMY.prototype={
$1(d){var x=null
return F.a5(this.a.$1(d),C.n,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+24}
A.lMX.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lMZ.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.lMu(d,u.e))
if(r==null)r=C.aE
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=F.a5(u.c.$1(d),C.n,t,C.u,t,t,t,t,t,t,!1,C.x)
w=B.a([],y.p)
v=J.cH(r)
if(v.gag(r)>1)C.d.D(w,v.qr(r,v.gag(r)-1))
w.push(E.Rn(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),new A.lMv(d)))
if(v.gf8(r))w.push(v.gb7(r))
return E.cDL(w,x,s)},
$S:z+2}
A.lMu.prototype={
$1(d){B.aC(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.lMv.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lFE.prototype={
$1(d){var x=this.b,w=this.c
if(d===!0){x=B.aU(x,y.N)
x.E(0,w)}else x=x.e3(B.cs([w],y.X))
return this.a.$1(x)},
$S:25}
A.l9o.prototype={
$1(d){var x=this.a.a.c
x.w=A7.eJ[d]
x.W()
return null},
$S:2}
A.l9p.prototype={
$0(){return new H.a6(new A.l95(this.a,this.b,this.c),null)},
$S:z+6}
A.l95.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n=null,m=e.b,l=m>=760,k=y.p,j=B.a([],k),i=this.a,h=this.b
if(l)j.push(F.B(B.a([F.R(i,1),new B.u(280,n,A.nn5(h),n)],k),C.h,n,C.b,C.j,32,n,n))
else C.d.D(j,B.a([i,A.nn5(h)],k))
switch(this.c.a){case 0:m=h.c
m.toString
m=E.d4(m)
x=(m==null?$.d2():m).b
m=h.c
m.toString
m=E.d4(m)
if(m==null)m=$.d2()
i=h.a.c
w=i.jd(i.Q)
i=h.a.c
v=i.b.e
u=AW.vv(i)
i=h.c
i.toString
i=B.S(i,C.z)
i=i==null?n:i.gT()
t=(i==null?C.w:i).a1(1)
i=h.a.c.b.b
s=new D.e(i).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(i).gna()
q=E.n76(n,s,n,u.b,n,n,new D.e(i).pI(w,v),160,u.a,r)
p=B.h(B.a([B.d(new D.e(h.a.c.b.b).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),n,n,n,n,n,n,n,n,n,x.x.u(m.a.w),n,n,n,n,n),B.d(new D.e(h.a.c.b.b).aZ(v),n,n,n,n,n,n,n,n,n,x.e,n,n,n,n,n),B.d(new D.e(h.a.c.b.b).pj(w,v),n,n,n,n,n,n,n,n,n,x.w,n,n,n,n,n)],k),C.v,n,C.b,C.j,4,C.c)
m=B.a([],k)
if(t>1.4)C.d.D(m,B.a([B.Q(q,n,n),p],k))
else m.push(F.B(B.a([q,F.R(p,1)],k),C.h,n,C.b,C.j,24,n,n))
if(w>0)m.push(A.o70(h,h.a.c.Q))
i=A.l4G(h)
m.push(E.Be(!1,B.d(new D.e(h.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),T.ed,!1,n,i))
m=B.h(m,C.k,n,C.b,C.j,12,C.c)
h=A.o6h(h,l)
m=l?F.B(B.a([F.R(m,2),F.R(h,3)],k),C.v,n,C.b,C.j,24,n,n):B.h(B.a([m,h],k),C.k,n,C.b,C.j,24,C.c)
break
case 1:m=l?(m-24)/2:n
o=A.o2y(h)
if(m==null){m=B.a([new A0.hS(A.nlo(h),150,8,n),A.nl2(h)],k)
if(o!=null)m.push(o)
m.push(A.nku(h,220))}else{i=B.aL(A.nlo(h),y.l)
if(o!=null)i.push(o)
m=B.a([new A0.hS(i,150,8,n),new A0.hS(B.a([A.nl2(h),A.nku(h,Math.max(220,m*7/12-52))],k),300,24,n)],k)}m=B.h(m,C.k,n,C.b,C.j,24,C.c)
break
default:m=n}j.push(m)
return B.h(j,C.k,n,C.b,C.j,24,C.c)},
$S:16}
A.l3n.prototype={
$0(){return this.a.a.c.jY(-1)},
$S:0}
A.l3o.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=this.a,p=q.c
p.toString
p=E.d4(p)
x=(p==null?$.d2():p).b.x
p=this.b
w=B.bc(r,r,r,r,r,r,r,r,r,x,p)
v=d.q(y.I).w
u=B.S(d,C.z)
u=u==null?r:u.gT()
t=AY.k8(r,w,v,u==null?C.w:u)
q=q.a.c
s=new D.e(q.b.b).pn(q.Q,!0)
return B.d(t<=e.b?p:C.A.ka(s," \u2013 "," \u2013\n"),r,r,r,r,r,r,r,r,r,x,C.a1,r,r,r,r)},
$S:96}
A.l3p.prototype={
$0(){return this.a.a.c.jY(1)},
$S:0}
A.l2N.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:119}
A.l2M.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:89}
A.l4Q.prototype={
$0(){return A.l3Y(this.a)},
$S:8}
A.l4i.prototype={
$1(d){return new A.aQB(this.a.a.c,this.b)},
$S:z+27}
A.l4h.prototype={
$1(d){var x=null
return B.a([E.Be(!1,B.d(new D.e(this.b.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),T.ed,!1,x,new A.l48(this.a,d))],y.p)},
$S:202}
A.l48.prototype={
$0(){var x=this.a.gba()
x=x==null?null:x.a.c.oO(x.gcc())
if(x===!0)this.b.$1(!0)},
$S:0}
A.l5_.prototype={
$0(){return A.l8l(this.a)},
$S:8}
A.l8P.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cDL(B.a([E.Rn(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.l8J(d)),E.Be(!1,B.d(new D.e(w).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.l8t(d))],y.p),x,v)},
$S:z+2}
A.l8J.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.l8t.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.l2F.prototype={
$0(){return this.biO()},
biO(){var x=0,w=B.aq(y.H),v=this,u,t,s,r,q,p,o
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
return B.ae(A.lMp(new A.l2x(p,u,r),new A.l2y(p,s,v.d,v.e,o,r),new D.e(u.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),t,s,r),$async$$0)
case 2:q=e
if(q!=null&&u.c!=null)v.f.$1(q)
return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.l2y.prototype={
$1(d){var x=this,w=x.f
return new A.aRT(x.b,x.c,x.d,x.e,new A.l2n(x.a,w),null,w.l("aRT<0>"))},
$S(){return this.f.l("aRT<0>(c)")}}
A.l2n.prototype={
$1(d){return this.a.a=d},
$S(){return this.b.l("~(0)")}}
A.l2x.prototype={
$1(d){var x=null
return B.a([E.Be(!1,B.d(new D.e(this.b.a.c.b.b).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.l2b(this.a,d))],y.p)},
$S(){return this.c.l("Y<b>(~([0?]))")}}
A.l2b.prototype={
$0(){return this.b.$1(this.a.a)},
$S:0}
A.l7o.prototype={
$1(d){var x=this.a
new A.l5w(x,d).$0()
x.W()
return null},
$S:z+28}
A.l5w.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.l7p.prototype={
$1(d){var x=this.a.a
return d===0?new D.e(x.c.b.b).j("System","\u0627\u0644\u0646\u0638\u0627\u0645","\u30b7\u30b9\u30c6\u30e0","System"):new D.e(x.c.b.b).wo(d)},
$S:4}
A.l7r.prototype={
$1(d){var x=this.a
new A.l5v(x,d).$0()
x.W()
return null},
$S:9}
A.l5v.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.l7s.prototype={
$1(d){return d.c},
$S:z+29}
A.l7t.prototype={
$1(d){var x=this.a
new A.l5t(x,d).$0()
x.W()
return null},
$S:z+30}
A.l5t.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.l7u.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aZ(C.i.a3(d*60))},
$S:z+31}
A.l7v.prototype={
$1(d){var x=this.a
new A.l5s(x,d).$0()
x.W()
return null},
$S:9}
A.l5s.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.l8d.prototype={
$1(d){var x,w=this.a.c
w.toString
x=this.b
return E.n77(w,new B.cF(d,!x,!1,!1,x,C.aO))},
$S:1573}
A.l7w.prototype={
$2(d,e){var x=this,w=null,v=x.a,u=x.d,t=x.b,s=y.p
if(e.b>=760)v=F.B(B.a([F.R(B.h(B.a([v,t,x.c],s),C.k,w,C.b,C.j,24,C.c),1),F.R(B.h(B.a([u,x.e],s),C.k,w,C.b,C.j,24,C.c),1)],s),C.v,w,C.b,C.j,32,w,w)
else{v=B.a([v,u,t],s)
u=x.f.c
u.toString
if(B.a2(u,C.ab,y.w).w.a.a>=600)v.push(x.e)
v.push(x.c)
v=B.h(v,C.k,w,C.b,C.j,24,C.c)}return v},
$S:47}
A.jmo.prototype={
$1(d){var x=this.a
x.n(new A.jmg(x,d))
x.a.r.$1(d)},
$S(){return this.a.$ti.l("~(1)")}}
A.jmg.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.iuN.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gcc(),p=q.f?q.js(r):C.dI,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.r4(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.n71(!0,u,p.v(0,"start"),m,u,o,l,q.gpQ(),n)
l=r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende")
o=q.c
m=C.q.cs(o,60)
o=C.q.a6(o,60)
o=E.mKO(!0,p.v(0,"end"),l,new A.iul(t),u,new R.eD(m,o,0))
m=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
l=B.a([],y.K)
for(x=y.z,w=0;w<3;++w){v=G.bl[w]
l.push(new E.Bf(v.a,D.aX(v.b,s),x))}s=E.fjx(l,m,new A.ium(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
m=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,o,s,E.Nh(C.ap,!1,u,!0,p.v(0,"note"),u,u,m,u,u,q,u,5,2,!1,new A.iun(t),u,u,u,!1,u,u,u,u,u)],y.p),C.k,u,C.b,C.f,16,C.c)},
$S:85}
A.iul.prototype={
$1(d){var x,w
if(d!=null){x=this.a
w=x.gcc()
new A.itU(x,d).$0()
w.W()}},
$S:z+7}
A.itU.prototype={
$0(){var x=this.b
return this.a.gcc().c=x.a*60+x.b},
$S:0}
A.ium.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.itT(x,d).$0()
w.W()
return null},
$S:1}
A.itT.prototype={
$0(){return this.a.gcc().d=this.b},
$S:0}
A.iun.prototype={
$1(d){var x=this.a,w=x.gcc()
new A.itS(x,d).$0()
w.W()
return null},
$S:1}
A.itS.prototype={
$0(){return this.a.gcc().e=this.b},
$S:0}
A.loZ.prototype={
$0(){return new H.a6(new A.lnX(this.a),null)},
$S:z+6}
A.lnX.prototype={
$2(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=null,a3=B.S(a4,C.z)
a3=a3==null?a2:a3.gT()
x=(a3==null?C.w:a3).a1(1)
w=a5.b
v=w>=590*x
if(v)w=(w-24)/2
if(x>=1.5||w/x<330)u="\n"
else u=this.a.a.c.b.b===G.ao?"\u060c ":" \xb7 "
a3=this.a
t=a3.a.c.gnR()
s=new D.e(a3.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute")
r=y.T
q=B.a([],r)
if(t.length===0)q.push(new A.lmU(a3))
for(p=t.length,o=0;o<t.length;t.length===p||(0,B.H)(t),++o)q.push(new A.lmV(a3,t[o]))
q.push(new A.lmW(a3,t))
n=new A.UD(s,q,AN.iT)
m=a3.a.c.god()
s=new D.e(a3.a.c.b.b).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
q=B.a([],r)
if(m.length===0)q.push(new A.lmX(a3))
for(p=H.a_(m,0,y.m),l=J.P(p.a),p=p.b,k=new H.a0(l,p);k.B();){j={}
i=k.c
i=i>=0?new B.v(p+i,l.gF()):B.M(B.X())
j.a=j.b=null
j.b=i.a
j.a=i.b
q.push(new A.lmY(j,a3))}q.push(new A.lmZ(a3))
h=new A.UD(s,q,A3.o9)
g=a3.a.c.gmX()
s=new D.e(a3.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche")
q=B.a([],r)
if(g.length===0)q.push(new A.ln_(a3))
for(p=g.length,o=0;o<g.length;g.length===p||(0,B.H)(g),++o)q.push(new A.ln0(g[o],a3))
f=new A.UD(s,q,A3.oa)
s=new D.e(a3.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t")
r=B.a([],r)
for(o=0;o<5;++o)r.push(new A.ln2(G.bT[o],a3))
e=new A.UD(s,r,A3.n5)
s=a3.a.c.jF(G.iX)
d=O.lr(new A.ln3(a3,u),a3.a.c.a.e.$0(),s,y.k)
s=new A.loo()
a0=new H.co(A.o8O(a3),a3.w)
a1=new H.co(A.o97(a3),a3.y)
r=a3.a.c.b.b
q=$.du()
p=new D.e(r).gct()[B.b7(q)-1]
l=r===G.ao?"\u060c ":" \xb7 "
q=new D.e(r).hK(q)
r=a3.c
r.toString
r=E.d4(r)
if(r==null)r=$.d2()
k=a3.c
k.toString
k=E.d4(k)
if(k==null)k=$.d2()
k=B.d(p+l+q,a2,a2,a2,a2,a2,a2,a2,a2,a2,r.b.x.u(k.a.w),a2,a2,a2,a2,a2)
r=new D.e(a3.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
q=a3.c
q.toString
q=E.d4(q)
p=y.p
q=B.a([B.h(B.a([k,B.J(a2,a2,a2,B.d(r,a2,a2,a2,a2,a2,a2,a2,a2,a2,(q==null?$.d2():q).b.b,a2,a2,a2,a2,a2),!1,a2,a2,a2,a2,a2,!1,a2,!1,a2,a2,!0,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,a2,C.o,a2)],p),C.v,a2,C.b,C.j,4,C.c)],p)
if(v)C.d.D(q,B.a([W.lN(a2,B.a([new W.fn(a2,a2,B.a([a0,C.an,a1],p))],y.S),A2.nR,U.dB,U.fG),A.o86(a3,n,e,t.length!==0),F.B(B.a([F.R(s.$1(B.a([h,f],p)),1),F.R(d,1)],p),C.v,a2,C.b,C.j,24,a2,a2)],p))
else C.d.D(q,B.a([a0,a1,B.jp(n,a3.x,a2,a2),h,e,d,f],p))
return s.$1(q)},
$S:10}
A.lmU.prototype={
$0(){var x=null
return E.x8(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lmV.prototype={
$0(){return A.o8t(this.a,this.b)},
$S:43}
A.lmW.prototype={
$0(){var x=null,w=this.a,v=w.a.c.b.b,u=B.d(new D.e(v).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t=this.b
v=t.length===0?x:B.d(new D.e(v).oa(new B.aV(t,new A.llX(),B.aM(t).l("aV<1>")).gag(0),t.length),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.x8(I.fdF,new A.llY(w),!1,v,u,x)},
$S:z+1}
A.llX.prototype={
$1(d){return d.y},
$S:z+4}
A.llY.prototype={
$0(){return this.a.bA(G.dd)},
$S:0}
A.lmX.prototype={
$0(){var x=null
return E.x8(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.lmY.prototype={
$0(){var x,w,v,u,t=null,s=this.b,r=this.a,q=r.a
r=r.b
x=q.a
w=x[4]
v=s.a.c.b.b
u=B.d(D.aX(x[3],v),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
return E.x8(new A.GF(new A.bhV(w,t),new H.aw("today-blocks-lead-"+r,y.O)),t,!1,B.d(new D.e(v).nQ(q)+A.mQA(s)+s.a.c.ca(x[4]),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),u,t)},
$S:43}
A.lmZ.prototype={
$0(){var x=null,w=this.a
return E.x8(I.fdO,new A.llW(w),!1,x,B.d(new D.e(w.a.c.b.b).j("View timesheet","\u0639\u0631\u0636 \u0633\u062c\u0644 \u0627\u0644\u0648\u0642\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3092\u8868\u793a","Stundenzettel anzeigen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:z+1}
A.llW.prototype={
$0(){return this.a.bA(G.fm)},
$S:0}
A.ln_.prototype={
$0(){var x=null
return E.x8(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.ln0.prototype={
$0(){var x=null,w=this.a,v=this.b,u=v.a.c.b.b,t=B.d(D.aX(w.b,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.x8(new A.GF(Ah.BQ,new H.aw("today-later-lead-"+w.a,y.O)),new A.llV(v,w),!1,B.d(new D.e(u).gct()[B.b7(w.f)-1]+A.mQA(v)+v.a.c.ca(w.d),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),t,x)},
$S:z+1}
A.llV.prototype={
$0(){return this.a.dz(this.b)},
$S:0}
A.ln2.prototype={
$0(){var x,w,v=null,u=this.a,t=u.a,s=this.b,r=s.a.c,q=r.b.b
u=u.b
x=D.aX(u,q)
q=B.d(D.aX(u,q),v,v,v,v,v,v,v,v,v,v,v,v,v,v,v)
w=r.jq(t)
A:{if(w!=null){u=s.a.c.b.b
u=D.aX(w.b,u)
break A}u=new D.e(s.a.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
break A}return E.x8(new A.aPP(x,new H.aw("today-team-lead-"+t,y.O)),v,!1,B.d(u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v),q,v)},
$S:z+1}
A.ln3.prototype={
$2(d,e){var x,w,v,u,t,s,r=this.a,q=new D.e(r.a.c.b.b).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten"),p=B.a([],y.T)
if(J.fd(r.a.c.z.a[0]))p.push(new A.llT(r))
for(x=H.a_(r.a.c.z.a[0],0,y.n),w=J.P(x.a),x=x.b,v=new H.a0(w,x),u=this.b;v.B();){t={}
s=v.c
s=s>=0?new B.v(x+s,w.gF()):B.M(B.X())
t.a=t.b=null
t.b=s.a
t.a=s.b
p.push(new A.llU(t,r,u,e))}return new A.UD(q,p,B9.qj)},
$S:z+33}
A.llT.prototype={
$0(){var x=null
return E.x8(x,x,!1,x,B.d(new D.e(this.a.a.c.b.b).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t."),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x)},
$S:43}
A.llU.prototype={
$0(){var x,w,v,u=this,t=null,s=u.a,r=s.b,q=s.a,p=q.a
switch(p[1].a){case 0:x=Y.cU
break
case 1:x=AI.lt
break
case 2:x=Ai.yW
break
case 3:x=B0.kc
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
return E.x8(new A.GF(x,new H.aw("today-feed-lead-"+r,y.O)),t,!1,B.d(v+u.c+B.kn(q," "," "),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),p,t)},
$S:z+1}
A.loo.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,24,C.c)},
$S:63}
A.lgq.prototype={
$3$level(d,e,f){var x=f?U.fG:U.mj
return W.lN(null,B.a([new W.fn(null,null,B.a([d,C.an,e],y.p))],y.S),A2.nR,U.dB,x)},
$2(d,e){return this.$3$level(d,e,!0)},
$S:176}
A.lie.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+4}
A.liJ.prototype={
$0(){var x=0,w=B.aq(y.H),v=this,u,t,s,r
var $async$$0=B.ar(function(d,e){if(d===1)return B.an(e,w)
for(;;)switch(x){case 0:t=v.b
s=t.a
r=v.a?new D.e(s.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"):new D.e(s.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
s=t.c
s.toString
x=2
return B.ae(E.emb(new A.ljj(r,t,v.c,v.d),s,!1,y.N),$async$$0)
case 2:u=e
if(t.c!=null&&u!=null){t=t.a.c
s=t.a
s.oe(u)
t.z=s.giY()
t.W()}return B.ao(null,w)}})
return B.ap($async$$0,w)},
$S:8}
A.ljj.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=o.a,l=B.d(m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),k=o.b,j=B.a([E.Rn(B.d(new D.e(k.a.c.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),new A.lj8(d))],y.p),i=o.c,h=C.i.H(i,1,1.6)
i=i>1.4?3:5
x=k.a.c.b.b
w=new D.e(x).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
x=new D.e(x).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=B.a([],y.e)
for(u=o.d,t=u.length,s=y.s,r=0;r<u.length;u.length===t||(0,B.H)(u),++r){q=u[r]
p=k.a.c
v.push(new E.Nc(D.aX(q.b,p.b.b),new A.lj9(d,q),B.a([p.ca(q.d)],s),n,n))}return E.cDL(j,B.J(n,n,n,new B.t(new B.E(0,1/0,0,52*h*i+56),E.n7_(!0,v,x,w,n),n),!1,n,n,n,n,n,!1,n,!1,n,n,n,n,n,n,n,n,n,n,n,n,n,m,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,C.o,n),l)},
$S:z+2}
A.lj8.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lj9.prototype={
$0(){B.aC(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lhP.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.e3(s.a)
x=new D.e(t).or(s)
u=new D.e(u.a.c.b.b).p6(x)
t=w.e
t=w.d?t.r:t.w
return new B.i5(B.J(v,v,v,AC.cL(C.F,B.d(x,L.ju,v,v,v,v,v,v,v,v,w.c.Q.wZ(t,Z.a4,44,1.1),v,C.U,v,v,v),AD.aB),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),v)},
$S:94}
A.lif.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lig.prototype={
$2(d,e){var x,w,v,u=this,t=null,s=u.a.a.c,r=s.b.b,q=E.Be(!1,B.d(new D.e(r).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),Am.Fz,!1,A9.hN,s.goE())
s=u.b.length===0
x=s?t:u.c
w=E.ks(B.d(new D.e(r).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.Fv,!1,A9.i0,x)
if(u.d)v=A8.tH(q,t,t,8,w,8)
else{s=s?t:u.c
v=E.Be(!1,B.d(new D.e(r).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),V.Fu,!1,t,s)}s=e.d<1/0?C.a8:C.T
return B.h(B.a([new F.at(1,s,u.e,t),v],y.p),C.k,t,C.cQ,C.f,12,C.c)},
$S:16}
A.ll5.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=B.S(d,C.z)
o=o==null?p:o.gT()
x=(o==null?C.w:o).a1(1)
w=e.b/x
o=this.a
v=o.a.c
u=new D.e(v.b.b).dI(v.gj9().length)
t=new D.e(o.a.c.b.b).aZ(this.b)
v=o.a.c.b.b
s=new A.cb_(new D.e(v).j("Open tasks","\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af","Offene Aufgaben"),u,new A.lkN(o),Ac.xN)
r=new A.cb_(new D.e(v).j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche"),t,new A.lkO(o),Ac.xO)
q=new A.edI(new D.e(v),this.c,w<260,p)
v=y.p
o=B.a([],v)
if(x>=1.5&&w<300)o.push(B.h(B.a([s,r],v),C.k,p,C.b,C.j,8,C.c))
else o.push(new AA.e6(F.B(B.a([F.R(s,1),F.R(r,1)],v),C.k,p,C.b,C.j,8,p,p),p))
if(e.d<1/0)o.push(F.R(q,1))
else o.push(new B.u(p,148*C.i.H(x,1,1.5),q,p))
return B.h(o,C.k,p,C.b,C.j,12,C.c)},
$S:16}
A.lkN.prototype={
$0(){return this.a.bA(G.dd)},
$S:0}
A.lkO.prototype={
$0(){return this.a.bA(G.fm)},
$S:0}
A.lgJ.prototype={
$0(){var x=this.b
return this.a.a.c.iU(B.a([x.a],y.s),!x.y)},
$S:0}
A.jsY.prototype={
$1(d){return d.a===this.a.c},
$S:104}
A.k7Z.prototype={
$1(d){var x,w,v,u,t,s,r,q=null,p=E.d4(d)
if(p==null)p=$.d2()
x=y.p
w=B.a([],x)
for(v=H.a_(this.a.d,0,y.cq),u=J.P(v.a),v=v.b,t=new H.a0(u,v);t.B();){s=t.c
s=s>=0?new B.v(v+s,u.gF()):B.M(B.X())
r=B.a([],x)
if(s.a>0)r.push(I.cwE)
r.push(s.b.$0())
C.d.D(w,r)}return E.fN(q,!1,new B.n(AL.cS,B.h(w,C.k,q,C.b,C.f,0,C.c),q),q,K.mK,q,p.r,!1,C.m,q)},
$S:z+34}
A.lvB.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ifR.prototype={
$2(d,e){var x,w=null,v=this.a,u=v.c
if(u<=0)v=B7.oB
else{v=v.d?A1.fF:C.m
x=e.d
v=E.fN(w,!1,new B.u(14,C.i.H(x*u,14,x),w,w),w,K.BM,w,7,!1,v,w)}return E.fN(w,!1,new B.a7(Ar.bh,w,w,v,w),w,K.qL,w,7,!1,C.m,w)},
$S:z+35}
A.lBv.prototype={
$1(d){return new E.a3c(d,null)},
$S:z+37}
A.lBe.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.cDL(B.a([E.Rn(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),new A.lAp(d)),E.ks(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lAq(d)),E.Be(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lAr(d))],y.p),u,v)},
$S:z+2}
A.lAp.prototype={
$0(){B.aC(this.a,!1).aQ(null)
return null},
$S:0}
A.lAq.prototype={
$0(){B.aC(this.a,!1).aQ(!1)
return null},
$S:0}
A.lAr.prototype={
$0(){B.aC(this.a,!1).aQ(!0)
return null},
$S:0}
A.lBV.prototype={
$0(){return this.a.bA(this.b)},
$S:0}
A.lzU.prototype={
$2(a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g=null,f="Settings",e="Add entry",d="\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644",a0="\u8a18\u9332\u3092\u8ffd\u52a0",a1="Eintrag hinzuf\xfcgen",a2="maya",a3="Fieldwork Studio",a4=this.a,a5=a4.a.c
if(!a5.f){a5=a5.b.b
x=B.d(new D.e(a5).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
return new A.GR(E.a3b(B.a([E.Be(!1,B.d(new D.e(a5).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),g,!1,g,new A.lz0(a4))],y.p),I.dxQ,g,x,K.td),g,g,!0,1136,g)}a5=B.a2(a6,C.ab,y.w).w.a.a
if(a5<600)a5=N.bp
else a5=a5<1024?N.cG:N.bV
w=a5===N.bp
a5=B.a([],y._)
for(x=H.a_(B.a([new B.v(a4.w,N.aF),new B.v(a4.x,N.br),new B.v(a4.y,N.br),new B.v(a4.z,N.aF)],y.U),0,y.b),v=J.P(x.a),x=x.b,u=new H.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.X())
s=t.a
r=t.b
t=a4.a.c.b.b
a5.push(new E.a3d(r.a,new B.N(new D.e(t).gkn()[s].a,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),new B.N(new D.e(t).gkn()[s].b,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),r.b))}x=a4.a.c
v=x.CW
u=B.a([],y.a)
for(q=0;q<4;++q){p=G.bK[q]
t=p.a
o=A4.r8[t]
A:{if(G.fm===p&&w){t=new D.e(a4.a.c.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Stunden")
break A}if(G.pe===p&&w){t=new D.e(a4.a.c.b.b).j(f,"\u0627\u0644\u0636\u0628\u0637","\u8a2d\u5b9a","Optionen")
break A}n=new D.e(a4.a.c.b.b)
t=[n.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),n.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),n.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),n.j(f,"\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][t]
break A}u.push(new E.HH(new B.c1(o,g,g,g,g,g,g,g,g,g,g,g,g,g),t))}t=a4.a.c
o=t.r
n=t.as==null
if(w)m=!n||o===G.fm||o===G.pe
else m=!1
if(m)m=g
else{m=t.b.b
l=new D.e(m).j(e,d,a0,a1)
m=new D.e(m).j(e,d,a0,a1)
l=E.Rq(E.n75(T.ed,A.l4G(a4),m),l)
m=l}l=A.l4G(a4)
k=t.b.b
l=E.Be(!1,B.d(new D.e(k).j(e,d,a0,a1),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),T.ed,!1,g,l)
k=new D.e(k).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto")
t=t.d0(a2)
j=a4.a.c.d0(a2)
i=B.d(a4.a.c.d0(a2),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g)
h=a4.a.c
t=B.J(g,!0,g,E.x8(new A.aPP(j,g),new A.lz1(a4),!1,B.d(new D.e(h.b.b).j(a3,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",a3),g,g,g,g,g,g,g,g,g,g,g,g,g,g,g),i,g),!1,g,g,g,g,g,!0,g,!1,g,g,g,g,g,g,g,g,g,g,g,g,g,k+", "+t,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,g,C.o,g)
switch(h.r.a){case 0:k=A.o9o(a4)
break
case 1:k=A.o5X(a4)
break
case 2:k=A.o6R(a4)
break
case 3:k=A.o6E(a4)
break
default:k=g}return E.n7w(new E.b0X(u,o.a,new A.lz2(a4),k,g,!1,I.fgb,m,l,t,n,g),x.gpS(),v,a5)},
$S:11}
A.lz0.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fg(G.bk)
return null},
$S:0}
A.lz2.prototype={
$1(d){return this.a.bA(G.bK[d])},
$S:2}
A.lz1.prototype={
$0(){return this.a.bA(G.pe)},
$S:0}
A.k6X.prototype={
$1(d){var x=null
return new B.a7(C.aV,x,x,new B.t(new B.E(0,this.a.a.r,0,1/0),d,x),x)},
$S:24}
A.ks_.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfG(),u=v.b,t=E.mW4(u.r,u.f,C.ad),s=E.mW4(u.r,u.f,C.I),r=x
switch(u.a.a){case 0:break
case 1:r=C.ad
break
case 2:r=C.I
break}return E.n6T(r,new A.krZ(w,u),s,!1,new A.cfm(v,w.e),new B.lI(u.b.b,x,x),x,L.ib,t,"Stint")},
$S:z+38}
A.krZ.prototype={
$2(d,e){var x,w,v,u,t=null,s=this.b,r=B.a2(d,t,y.w).w,q=s.d
if(q==null){q=B.S(d,C.z)
q=q==null?t:q.gT()
if(q==null)q=C.w}else q=new B.c4(q)
q=r.oX(!0,q)
r=this.a
x=B.ay(y.u,y.M)
for(w=[!1,!0],v=0;v<2;++v){u=w[v]
x.a2(0,new B.cF(C.cX,!u,!1,!1,u,C.aO),new A.krX(r))}e.toString
return new O.ho(s,B.hm(Bc.Ed(new AK.hv(x,e,t),new A.krY(r)),q),t)},
$S:z+25}
A.krY.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.ic()},
$S:0}
A.krX.prototype={
$0(){var x=this.a.e.gba()
return x==null?null:x.hz()},
$S:0};(function installTearOffs(){var x=a._instance_0u,w=a._instance_1u
x(A.bV7.prototype,"git","cf",9)
var v
w(v=A.c5Q.prototype,"gb5","b2",3)
w(v,"gaC","aT",3)
w(v,"gbg","aR",3)
w(v,"gbc","aW",3)
x(v=A.bn5.prototype,"gij","hz",8)
x(v,"gis","eo",9)
x(v,"glc","ic",8)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.k,[A.bUR,A.aRT,A.aQB,A.GR,A.bMc,A.cfm])
v(B.l,[A.bV7,A.c2L,A.bVm,A.bn5,A.dV3,A.e38])
v(B.dW,[A.imw,A.imx,A.is9,A.irx,A.io6,A.io5,A.jPX,A.jQ1,A.jQ_,A.kYq,A.kYc,A.kXl,A.kWT,A.kVc,A.kW_,A.kMX,A.kMT,A.kO4,A.kQi,A.kPU,A.lFu,A.l95,A.l3o,A.l7u,A.l7w,A.iuN,A.lnX,A.ln3,A.lif,A.lig,A.ll5,A.lvB,A.ifR,A.lzU,A.ks_,A.krZ])
v(B.da,[A.in5,A.in6,A.ire,A.irf,A.irg,A.inD,A.inE,A.irh,A.iri,A.irj,A.io2,A.io3,A.io4,A.i0h,A.jW4,A.jQ0,A.jPZ,A.jPY,A.kYO,A.kYN,A.kYE,A.kXq,A.kXp,A.kXn,A.kXo,A.kTX,A.kVh,A.kVU,A.kUz,A.kUy,A.kUw,A.kUv,A.kMh,A.kMi,A.kTs,A.kQI,A.kPj,A.kPk,A.kPl,A.kPm,A.kQY,A.kPV,A.lMY,A.lMX,A.lMZ,A.lMu,A.lFE,A.l9o,A.l2N,A.l2M,A.l4i,A.l4h,A.l8P,A.l2y,A.l2n,A.l2x,A.l7o,A.l7p,A.l7r,A.l7s,A.l7t,A.l7v,A.l8d,A.jmo,A.iul,A.ium,A.iun,A.llX,A.loo,A.lgq,A.lie,A.ljj,A.lhP,A.jsY,A.k7Z,A.lBv,A.lBe,A.lz2,A.k6X])
v(B.j,[A.aRD,A.ddY,A.GF,A.bhV,A.c_5,A.cb_,A.UD,A.edI,A.djf,A.e3h,A.aPP])
u(A.doK,B.dg)
u(A.TW,B.dM)
u(A.ehI,B.I)
u(A.ehJ,A.ehI)
u(A.c5Q,A.ehJ)
v(B.dS,[A.kSA,A.kVV,A.kVW,A.kVX,A.kVY,A.kVZ,A.kNn,A.kNo,A.kN8,A.kNp,A.kMj,A.kM5,A.kMk,A.kMl,A.kTJ,A.kTy,A.kT3,A.kTb,A.kSi,A.kOG,A.kOF,A.kOE,A.kOD,A.kQj,A.kQk,A.lMv,A.l9p,A.l3n,A.l3p,A.l4Q,A.l48,A.l5_,A.l8J,A.l8t,A.l2F,A.l2b,A.l5w,A.l5v,A.l5t,A.l5s,A.jmg,A.itU,A.itT,A.itS,A.loZ,A.lmU,A.lmV,A.lmW,A.llY,A.lmX,A.lmY,A.lmZ,A.llW,A.ln_,A.ln0,A.llV,A.ln2,A.llT,A.llU,A.liJ,A.lj8,A.lj9,A.lkN,A.lkO,A.lgJ,A.lAp,A.lAq,A.lAr,A.lBV,A.lz0,A.lz1,A.krY,A.krX])
u(A.dz3,B.ba)
u(A.dOM,B.k5)
x(A.ehI,B.ax)
w(A.ehJ,B.bj)})()
B.ct(b.typeUniverse,JSON.parse('{"bUR":{"k":[],"b":[]},"TW":{"dM":["I"],"e8":[],"f6":["I"],"eO":[]},"aRT":{"k":[],"b":[]},"aQB":{"k":[],"b":[]},"bVm":{"l":["aQB"]},"UD":{"j":[],"b":[]},"bn5":{"l":["cfm"]},"GR":{"k":[],"b":[]},"bMc":{"k":[],"b":[]},"cfm":{"k":[],"b":[]},"bV7":{"l":["bUR"]},"aRD":{"j":[],"b":[]},"ddY":{"j":[],"b":[]},"doK":{"dg":[],"aT":[],"b":[]},"c5Q":{"bj":["I","TW"],"I":[],"ax":["I","TW"],"O":[],"aZ":[],"ax.1":"TW","bj.1":"TW","bj.0":"I","ax.0":"I"},"c2L":{"l":["aRT<1>"]},"GF":{"j":[],"b":[]},"bhV":{"j":[],"b":[]},"dz3":{"ba":[],"aT":[],"b":[]},"dOM":{"I":[],"bJ":["I"],"O":[],"aZ":[]},"c_5":{"j":[],"b":[]},"cb_":{"j":[],"b":[]},"edI":{"j":[],"b":[]},"djf":{"j":[],"b":[]},"dV3":{"l":["GR"]},"e3h":{"j":[],"b":[]},"aPP":{"j":[],"b":[]},"e38":{"l":["bMc"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eQ"),g:x("E"),k:x("aW"),I:x("e5"),z:x("Bf<m>"),V:x("Bf<em>"),Y:x("Bf<en>"),W:x("HI<ep>"),d:x("o<f>"),P:x("o<a35>"),e:x("o<Nc>"),a:x("o<HH>"),q:x("o<arR>"),K:x("o<Bf<m>>"),Q:x("o<Bf<em>>"),Z:x("o<Bf<en>>"),o:x("o<Rp>"),i:x("o<HI<ep>>"),_:x("o<a3d>"),R:x("o<fC>"),r:x("o<cT>"),C:x("o<er>"),U:x("o<+(dO<l<k>>,jv)>"),f:x("o<+(r,r)>"),F:x("o<j2>"),s:x("o<m>"),S:x("o<fn>"),p:x("o<b>"),c:x("o<r?>"),T:x("o<b()>"),j:x("ak<fk>"),D:x("ak<l<k>>"),E:x("ak<bVm>"),t:x("ak<bn5>"),w:x("eS"),J:x("ep"),b:x("+(dO<l<k>>,jv)"),n:x("+at,kind,minutes,person,subject(aW,p6,x,m,+(m,m,m,m))"),m:x("+date,end,id,note,project,start(aW,x,m,+(m,m,m,m),m,x)"),x:x("I"),u:x("fY"),G:x("eg"),N:x("m"),B:x("em"),A:x("en"),v:x("lO<m>"),O:x("aw<m>"),l:x("b"),cq:x("b()"),L:x("TW"),y:x("y"),cb:x("r"),bL:x("x"),X:x("a8?"),H:x("~"),M:x("~()")}})();(function constants(){I.cwD=new E.arO(C.x,1,0,0,null)
I.ayT=new E.arO(C.y,1,0,0,null)
I.cwE=new E.arO(C.y,1,12,12,null)
I.cwU=new E.arS(null,56,10,null)
I.dwR=new B.c1(V.Fr,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dpl=new B.i(57677,"Lucide","lucide_icons_flutter",!1)
I.dwZ=new B.c1(I.dpl,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dxd=new B.c1(Ak.Fs,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.dxo=new B.c1(B3.uQ,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.daq=new B.i(57614,"Lucide","lucide_icons_flutter",!1)
I.dxQ=new B.c1(I.daq,null,null,null,null,null,null,null,null,null,null,null,null,null)
I.eNb=new B.u(null,96,null,null)
I.eP_=new Ad.oa(I.eNb,null)
I.fdr=new A.c_5(!0,10,AJ.kZ)
I.fdx=new A.GF(Aw.wN,null)
I.fdF=new A.GF(Af.uT,AO.pw)
I.fdO=new A.GF(Ag.qS,null)
I.fgb=new A.e3h(null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"oMZ","nID",()=>{var w,v,u,t,s=B.a([],B.L("o<dX>"))
for(w=K.aQ1.giD(),w=w.gaO(w);w.B();){v=w.gF()
u=v.a
t=v.b.a[0]
v=A.nAW(E.mUL(u,C.ad))
s.push(B5.azf(A.nAW(E.mUL(u,C.I)),u,t,v))}return s})
x($,"oNI","nJ0",()=>$.nID())
x($,"oL8","nHn",()=>{var w,v,u,t,s=B.a([],B.L("o<oD>"))
for(w=$.nJ0(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wy(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["YDty+imSYRJXqFcdsvsDCdW2qEA="]=a.current})($__dart_deferred_initializers__);