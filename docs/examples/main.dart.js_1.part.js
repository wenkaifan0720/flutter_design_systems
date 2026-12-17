((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={aXJ:function aXJ(d,e,f,g){var _=this
_.c=d
_.e=e
_.f=f
_.a=g},eyF:function eyF(){},eyC:function eyC(d){this.a=d},eyA:function eyA(d,e){this.a=d
this.b=e},eyD:function eyD(d,e){this.a=d
this.b=e},eyB:function eyB(d,e,f){this.a=d
this.b=e
this.c=f},eyE:function eyE(d){this.a=d},
nOa(d){var x,w,v,u,t,s=null,r=Q.we(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aX(q)
w=new D.e(d.a.c.b.b).mF(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aX(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=K.dS
break A}t=K.eR
break A}r=A.n6Z(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aX(o)
u=new D.e(d.a.c.b.b).mF(o)
return B.a([r,A.n6Z(s,s,new D.e(d.a.c.b.b).pZ(n),w,s,x,u)],y.X)},
owA(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pg(x.gpz(),t)
x=A.n6Z(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nNi(d,e,f){var x=null
return E.FK(B.h(B.a([new E.a23(new B.aI(new A.kfi(e),x),x,G.eus,x),f],y.p),C.k,x,C.b,C.j,8,C.c),!1,x,x,x,x)},
nNP(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wc(d.a.c),t=d.a.c,s=t.b.b
return A.nNi(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.bu2(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).glb(),Q.wd(t),null))},
nNw(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){q=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.c5(m)
p.push(B.d(q,w,w,w,w,w,w,w,w,w,(m==null?$.c2():m).b.e,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.c5(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c2():m).b.e,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wa(n)
x=d.a.c
C.d.D(p,B.a([o,new E.buf(n,m,new A.kfA(d),new D.e(x.b.b).glb(),Q.wb(x),e,w)],q))}return A.nNi(d,r,B.h(p,C.k,w,C.b,C.j,12,C.c))},
ouF(d){var x=null
return AP.vG(B.J(x,x,x,B.tS(C.m,x,d.e,C.dZ,B.uK(),new A.jfe(d),x,x,C.j2,!1,x,C.jf),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.jff(d),y.H)},
ouA(d,e){return new I.a5(new A.jeR(d),null)},
ouy(a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i="Clear",h="\u0645\u0633\u062d",g="\u30af\u30ea\u30a2",f="Leeren",e=a2.a.c,d=e.c,a0=e.gjo(),a1=J.hg(a2.a.c.z.a[3])&&d.gne()
e=a2.a.c
x=e.gdU()
e=e.b.b
w=B.d(new D.e(e).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
v=y.p
w=E.aXF(B.a([a2.Tj(AK.qa,new D.e(e).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren"),x),a2.gxa()],v),j,w)
e=a2.a.c.b.b
u=new D.e(e).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
t=new D.e(e).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
t=E.nqK(new D.e(e).j(i,h,g,f),a2.f,u,new A.jeB(a2),t)
u=A.ouE(a2)
e=d.gj_()
s=a2.a
if(e===0)e=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{e=s.c.b.b
e=new D.e(e).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(e).dI(d.gj_())+")"}u=E.jw(B.d(e,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),G.dCq,!1,j,u)
e=a2.a.c
s=e.e
e=e.b.b
e=B.a([t,F.bc(M.L,B.a([u,E.jw(B.d(s?new D.e(e).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(e).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,!1,j,new A.jeC(a2))],v),M.av,C.y,M.L,4,8,j)],v)
if(d.gj_()>0){u=B.a([],v)
t=d.a
if(t!==L.fl)u.push(E.nqz(B.d(new D.e(a2.a.c.b.b).tk(t),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),new D.e(a2.a.c.b.b).j(i,h,g,f),new A.jeD(a2),j,!0))
for(t=d.d,t=t.gaO(t);t.B();){s=t.gF()
u.push(new E.abk(new B.N(a2.a.c.c4(s),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,new A.jeE(a2,s),new D.e(a2.a.c.b.b).j(i,h,g,f),j))}for(t=d.e,t=t.gaO(t);t.B();){s=t.gF()
u.push(new E.abk(new B.N(a2.a.c.cW(s),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,new A.jeF(a2,s),new D.e(a2.a.c.b.b).j(i,h,g,f),j))}e.push(A6.i3(u,M.av,8,8))}u=a2.a.c
if(u.e){t=y.N
u=B.J(j,j,j,E.n71(B.d(new D.e(u.b.b).on(T.fI(u.d,t).a.a),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),Z.a29),!1,j,j,j,j,j,!1,j,!1,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,!0,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,C.o,j)
s=new D.e(a2.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
r=B.a([],v)
for(q=A.nLT(a2,T.fI(a2.a.c.d,t)),p=y.v,o=0;o<3;++o){n=q[o]
m=n.b
l=a2.a.c
k=B.mz(t)
k.D(0,l.d)
l=new T.lE(k,p).gaf(0)===0?j:n.c
r.push(new E.buq(m,new E.abl(new B.c4(n.a,17,j,j,j,j,j,j,j,j,j,j,j,j),m,l,j,j,j),j))}t=E.n73(r,s)
s=a2.a.c
e.push(F.bc(M.L,B.a([u,t,E.jw(B.d(new D.e(s.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,!1,j,s.gom())],v),M.ax,C.y,M.L,8,8,j))}e.push(a2.jS(new A.jeG(a0,a1,a2)))
return E.nqJ(A.aXT(B.h(e,C.k,j,C.b,C.j,12,C.c),j,!0,w),x)},
ouB(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.cs([t],s),q=A.nLU(d,r),p=d.a.c,o=p.b.b,n=new D.e(o).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen"),m=e.b
o=B.d(D.aW(m,o),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
p=p.c4(e.d)
x=d.a.c.b.b
w=x===H.ao?"\u060c ":" \xb7 "
x=B.d(p+w+new D.e(x).hI(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
p=d.a.c
if(p.e)p=T.fI(p.d,s).a.k(0,t)
else{p=p.as
p=(p==null?u:p.b.a)===t}w=d.a.c
if(w.e){t=T.fI(w.d,s).a.k(0,t)
t=E.csE(new A.jeT(d,e),D.aW(m,d.a.c.b.b),!1,t)}else t=new E.WJ(w.cW(e.e),30,u,u)
v=new E.btT(q,E.HO(!1,u,t,new A.jeU(d,e),p,!1,u,x,o,u),n,u)
if(d.a.c.e)return v
return F.C(B.a([F.R(v,1),new B.n(AJ.mh,A.ouz(d,r),u)],y.p),C.h,u,C.b,C.j,0,u,u)},
ouz(d,e){return E.nqF(new A.jeH(d,e),A.nLU(d,e),new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen"))},
nLU(d,e){var x,w,v,u,t,s,r=null,q=y.aJ,p=B.a([],q)
for(x=I.a_(A.nLT(d,e),0,y.aL),w=J.P(x.a),x=x.b,v=new I.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Z())
t=u.b
s=B.a([],q)
if(u.a===2)s.push(AI.HK)
s.push(new AH.cV(t.b,r,r,t.c,r,r,r,r,!1,!1))
C.d.D(p,s)}return p},
nLT(d,e){var x,w,v,u=e.gf9(e)&&J.n8(d.a.c.z.a[3],new A.jes(e)).cK(0,new A.jet()),t=d.a
if(u){x=t.c
w=new D.e(x.b.b).j("Reopen","\u0625\u0639\u0627\u062f\u0629 \u0641\u062a\u062d","\u672a\u5b8c\u4e86\u306b\u623b\u3059","Wieder \xf6ffnen")
v=w
w=x
x=v}else{x=t.c
w=new D.e(x.b.b).j("Mark done","\u062a\u062d\u062f\u064a\u062f \u0643\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u306b\u3059\u308b","Als erledigt markieren")
v=w
w=x
x=v}t.toString
w=w.b.b
return B.a([new B.Ms(Ad.jt,x,new A.jeu(d,e,u)),new B.Ms(AF.FW,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.jev(d,e)),new B.Ms(AG.nj,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.jew(d,e))],y.a8)},
c49(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$c49=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cG(),$async$c49)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$c49,w)},
dF9(d,e){var x=0,w=B.ar(y.H),v,u,t,s
var $async$dF9=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:s=d.c
s.toString
v=d.a.c.b.b
u=new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
x=2
return B.ae(A.maK(null,new A.jeJ(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),s,u,y.N),$async$dF9)
case 2:t=g
x=t!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.c49(d,e,new A.jeK(d,e,t)),$async$dF9)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$dF9,w)},
nLV(d){var x
d.f.fK(M.ds)
x=d.a.c
new A.jeS().$1(x.c)
x.W()},
ouD(d){return new A.jfa(d)},
jeV(d){return A.ouC(d)},
ouC(d){var x=0,w=B.ar(y.H),v,u,t,s,r
var $async$jeV=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:t={}
s=d.a.c
r=s.c
t.a=r.a
t.b=r.b
t.c=r.d
t.d=r.e
v=d.c
v.toString
s=s.b.b
u=new D.e(s).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
x=2
return B.ae(A.maK(new A.jf8(t,d),new A.jf9(t,d),new D.e(s).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,u,y.H),$async$jeV)
case 2:return B.ap(null,w)}})
return B.aq($async$jeV,w)},
ouE(d){return new A.jfb(d)},
oFQ(d){return new I.a5(new A.m3y(d),null)},
maK(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mbH(x,i))
return E.o4a(e,g,v==null?C.aC:v,w,i)}return E.n_d(new A.mbI(d,h,e,f,i),g,i)},
oBp(d){var x=null,w=d.a.c,v=w.w
w=B.d(new D.e(w.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=E.aXF(B.a([d.gxa()],y.p),x,w)
return A.aXT(d.jS(new A.lAM(d,v)),x,!0,w)},
nQl(d){var x,w=null,v=new A.lAn(d),u=v.$3(AQ.r9,new D.e(d.a.c.b.b).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche"),-1),t=d.a.c
t=new D.e(t.b.b).oZ(t.Q,!0)
x=d.c
x.toString
x=E.c5(x)
return F.C(B.a([u,F.R(B.d(t,w,w,w,w,w,w,w,w,w,(x==null?$.c2():x).b.f,C.a1,w,w,w,w),1),v.$3(AR.r8,new D.e(d.a.c.b.b).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"),1)],y.p),C.h,w,C.b,C.j,8,w,w)},
oBn(a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Hours logged",g="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",f="Erfasste Stunden",e=a2.a.c,d=e.Q,a0=e.ml(d),a1=J.kz(7,y.k)
for(x=0;x<7;++x)a1[x]=B.U(B.an(d),B.av(d),B.aF(d)+x,0,0,0,0)
w=a2.a.c.jc(d)
e=a2.a.c
v=e.b.e
u=AS.vc(e)
e=a2.c
e.toString
e=B.S(e,C.z)
e=e==null?i:e.gS()
t=(e==null?C.w:e).Z(1)
e=a2.c
e.toString
e=E.c5(e)
s=(e==null?$.c2():e).b
e=a2.a.c.b.b
r=new D.e(e).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
q=new D.e(e).gn4()
p=E.nqE(i,r,i,u.b,i,new D.e(e).ps(w,v),160*C.i.G(t,1,1.6),u.a,q)
q=a2.a.c.b.b
e=y.p
o=B.h(B.a([B.d(new D.e(q).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),i,i,i,i,i,i,i,i,i,s.r,i,i,i,i,i),B.d(new D.e(q).aX(v),i,i,i,i,i,i,i,i,i,s.c,i,i,i,i,i),B.d(new D.e(a2.a.c.b.b).oV(w,v),i,i,i,i,i,i,i,i,i,s.e,i,i,i,i,i)],e),C.v,i,C.b,C.j,4,C.c)
q=B.a([],e)
if(t>1.4)C.d.D(q,B.a([B.Q(p,i,i),o],e))
else q.push(F.C(B.a([p,F.R(o,1)],e),C.h,i,C.b,C.j,18,i,i))
e=B.a([],y.s)
for(n=0;n<7;++n){m=a1[n]
r=a2.a.c.b.b
e.push(r===H.ao?H.cd[B.b5(m)-1]:new D.e(r).gcr()[B.b5(m)-1])}r=new D.e(a2.a.c.b.b).j(h,g,"\u8a18\u9332\u3057\u305f\u6642\u9593",f)
l=B.a([],y.n)
if(a0.length!==0)for(k=a2.a.c.hq(d),n=0;n<7;++n)l.push(k[n]/60)
r=B.a([new E.MY(r,l)],y.Q)
l=a2.a.c.b.b
k=new D.e(l).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
l=new D.e(l).j(h,g,"\u8a18\u9332\u3057\u305f\u6642\u9593",f)
j=a2.c
j.toString
j=B.S(j,C.z)
j=j==null?i:j.gS()
q.push(E.nqx(k,154+24*C.i.G((j==null?C.w:j).Z(1)-1,0,1),e,l,r,new A.lAm(a2)))
e=A.nQm(a2)
q.push(E.HN(!1,B.d(new D.e(a2.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),A4.aCq,i,e))
return E.FK(B.h(q,C.k,i,C.b,C.j,16,C.c),!1,i,i,i,i)},
oBm(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.ml(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gS()
x=(a0==null?C.w:a0).Z(1)>=1.6
if(a2.length===0)return E.btZ(d,d,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pt(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nj(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).ni(r)
p=a3.a.c
p=new D.e(p.b.b).aX(p.hq(a1)[B.b5(r)-1])
o=B.a([],w)
for(n=C.d.gaO(a2),m=new B.mb(n,new A.lAk(r));m.B();){l=n.gF()
k=a3.a.c.b.b
j=l.a
i=D.aW(j[3],k)
k=new D.e(k).fO(j[5])
h=new D.e(a3.a.c.b.b).fO(j[1])
g=a3.a.c
f=g.b.b===H.ao?"\u060c ":" \xb7 "
g=g.c4(j[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aX(j[1]-j[5]):""
j=x?d:new B.N(new D.e(a3.a.c.b.b).aX(j[1]-j[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.abn(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,j,d,!1,d,!1,d,d))}v.push(new E.a22(new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.nqv(v,a0,B5.dF,!0,new A.lAl(a3,a1),y.k)},
lAp(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lAp=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:t=new B.al(null,y.dc)
s=d.c
s.toString
v=d.a.c.b.b
u=new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
x=2
return B.ae(A.maK(new A.lAr(d,t),new A.lAs(d,t),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),s,u,y.y),$async$lAp)
case 2:if(f===!0&&d.c!=null){s=d.c
s.toString
E.n_i(s,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$lAp,w)},
nQm(d){return new A.lAt(d)},
oBo(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i="Fieldwork Studio",h="Theme",g="\u0627\u0644\u0645\u0638\u0647\u0631",f="Erscheinungsbild",e="System",d="\u0627\u0644\u0646\u0638\u0627\u0645",a0="\u30b7\u30b9\u30c6\u30e0",a1="Anzeigedichte",a2="Standard",a3="Weekly target",a4="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a5="Wochenziel",a6=a9.a.c.b,a7=B.d(new D.e(a6.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),a8=y.p
a7=E.aXF(B.a([a9.gxa()],a8),j,a7)
x=a9.a.c
w=B.d(new D.e(x.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
x=x.cW("maya")
v=B.d(a9.a.c.cW("maya"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
u=a9.a.c.b.b
w=E.WN(B.a([E.HO(!1,j,new E.WJ(x,30,j,j),j,!1,j,j,B.d(new D.e(u).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),v,j),E.HO(!0,j,AV.G2,new A.lAD(a9),!1,!1,j,j,B.d(new D.e(u).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j)],a8),w,j,j)
u=B.a([],a8)
x=a9.c
x.toString
if(B.a2(x,C.aa,y.w).w.a.a<600){x=a9.c
x.toString
x=B.S(x,C.z)
x=x==null?j:x.gS()
x=(x==null?C.w:x).Z(1)>1.4}else x=!1
v=a9.a
t=a6.a
if(x){x=new D.e(v.c.b.b).j(h,g,"\u30c6\u30fc\u30de",f)
v=B.a([],y.K)
for(s=y.Y,r=0;r<3;++r){q=L.iw[r]
p=new D.e(a9.a.c.b.b)
v.push(new E.qm(q,new B.N([p.j(e,d,a0,e),p.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),p.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][q.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aXV(v,x,new A.lAE(a6),t,y.h))}else{x=v.c.b.b
v=B.d(new D.e(x).j(h,g,"\u30c6\u30fc\u30de",f),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
x=new D.e(x).j(h,g,"\u30c6\u30fc\u30de",f)
s=B.a([],y.A)
for(p=y.q,r=0;r<3;++r){q=L.iw[r]
o=new D.e(a9.a.c.b.b)
s.push(new E.qQ(q,new B.N([o.j(e,d,a0,e),o.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),o.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][q.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),p))}C.d.D(u,B.a([new E.MZ(v,!0,j,j),E.eAn(j,new A.lAF(a6),s,x,t,y.h)],a8))}x=a9.a.c.b.b
v=new D.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a6.d
if(t==null)t=0
s=y.G
x=B.a([new E.qm(0,B.d(new D.e(x).j(e,d,a0,e),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s)],y.ae)
for(p=[1,1.5,2],r=0;r<3;++r){n=p[r]
o=new D.e(a9.a.c.b.b)
m=o.dI(C.i.a1(n*100))
l=m+"%"
x.push(new E.qm(n,new B.N(o.j(l,m+"\u066a",l,m+"\xa0%"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aXV(x,v,new A.lAG(a6),t,y.cb))
x=new D.e(a9.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a6.b
t=B.a([],y.r)
for(s=y.x,r=0;r<4;++r){k=H.i8[r]
t.push(new E.qm(k,new B.N(k.c,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aXV(t,x,new A.lAH(a6),v,y.aV))
u.push(new E.MZ(B.d(new D.e(a9.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",a1),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,j))
x=a9.a.c.b.b
v=new D.e(x).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",a1)
t=a6.c
s=y.V
u.push(E.eAn(j,new A.lAI(a6),B.a([new E.qQ(!1,B.d(new D.e(x).j(a2,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a2),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s),new E.qQ(!0,B.d(new D.e(x).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s)],y.a),v,t,y.y))
u=E.FK(B.h(u,C.k,j,C.b,C.j,10,C.c),!1,j,j,j,j)
t=a9.a.c.b.b
v=B.d(new D.e(t).j(a3,a4,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a5),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
s=a6.e
s=E.FK(B.h(B.a([new E.MZ(v,!0,j,j),B.Q(E.nqD(new A.lAJ(a9),j,60,5,new A.lAK(a6),new D.e(t).j(a3,a4,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a5),1,s/60),j,j)],a8),C.k,j,C.b,C.j,8,C.c),!1,j,j,j,j)
t=a9.a.c.b.b
v=B.d(new D.e(t).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
return A.aXT(new B.a7(C.N,j,1,new B.t(AU.jW,B.h(B.a([w,u,s,E.WN(B.a([E.HO(!1,j,j,j,!1,j,j,j,B.d(new D.e(t).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j)],a8),v,j,j)],a8),C.k,j,C.b,C.j,15,C.c),j),j),j,!0,a7)},
oDI(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=E.aXF(B.a([d.Tj(Ax.ow,new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),d.gip()),new I.co(d.gxa(),d.z)],y.p),x,v)
return A.aXT(d.jS(new A.lNJ(d)),x,!0,v)},
oCZ(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h=d.c
h.toString
h=E.c5(h)
x=(h==null?$.c2():h).a
h=d.c
h.toString
h=E.c5(h)
w=(h==null?$.c2():h).b
h=d.a.c
v=h.z.a[4]
u=h.jk("maya")
h=u==null
t=!h&&v!=null
s=d.a.c.gj7()
r=B.aM(s).l("aV<1>")
q=B.aL(new B.aV(s,new A.lHR(v),r),r.l("b7.E"))
s=new A.lHT(d,t,q)
r=new A.lHW(d,v,w,x)
p=E.qR(x,x.k1,10)
if(d.a.c.b.b===H.ao)o=0
else{o=d.c
o.toString
o=B.S(o,C.z)
o=o==null?i:o.gS()
o=(o==null?C.w:o).Z(2)}o=B.eC(new E.pD(t,9,i,Ap.ny),new B.p(0,o),!0)
n=d.a
n=t?new D.e(n.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=x.k2
l=y.p
n=F.C(B.a([o,new F.au(1,C.R,B.d(n,Aq.m7,i,i,i,i,i,i,i,i,w.r.u(m),i,i,i,i,i),i)],l),C.h,i,C.b,C.j,8,i,i)
h=h?i:u.a
o=v==null
k=d.a
if(o)r=r.$1(k.c.a.e.$0())
else{k=k.c.jw(C.eI)
k=O.lm(new A.lHS(r),d.a.c.a.e.$0(),k,y.k)
r=k}r=B.a([n,new A.cjQ(h,r,i)],l)
if(!o)r.push(B.d(new D.e(d.a.c.b.b).oo(v.a),i,i,i,i,i,i,i,i,i,w.e.u(m),i,i,i,i,i))
h=B.h(r,C.v,i,C.b,C.j,5,C.c)
r=B.a([],l)
if(t){o=d.a.c
r.push(E.HN(!1,B.d(new D.e(o.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),G.dDi,Y.hH,o.goq()))}if(t){if(q.length===0)s=i
r.push(E.jw(B.d(new D.e(d.a.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,Y.i0,s))}else{if(q.length===0)s=i
r.push(E.HN(!1,B.d(new D.e(d.a.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),A4.aCr,Y.hH,s))}j=t?Am.tq(C.d.gai(r),i,i,6,C.d.gb5(r),8):F.C(B.a([F.R(C.d.gcL(r),1)],l),C.h,i,C.b,C.j,0,i,i)
s=d.a
if(t){s=s.c.b.b
s=D.aW(u.b,s)}else s=new D.e(s.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
s=B.a([B.d(s,i,i,i,i,i,i,i,i,i,w.b,i,i,i,i,i)],l)
if(t)s.push(B.d(d.a.c.c4(u.d),i,i,i,i,i,i,i,i,i,w.e,i,i,i,i,i))
else if(q.length===0)s.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),i,i,i,i,i,i,i,i,i,w.e,i,i,i,i,i))
return B.h(B.a([new E.jn(p,new B.n(A3.f3,h,i),An.lb),B.h(s,C.v,L.jg,C.b,C.j,4,C.c),j],l),C.k,i,C.cU,C.j,12,C.c)},
oCl(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.c5(s)
if(s==null)s=$.c2()
x=d.a.c
w=x.z.a[4]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.aW(e.b,x.b.b),x.c4(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return N.bB(t,!1,new A.lET(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new I.ax("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.lEU(d,e),t,K.em,!1,t,C.d.aC(x,", "),t,t,t,t)},
nQG(d,e,f,g,h){var x,w=null,v=d.c
v.toString
v=E.c5(v)
x=(v==null?$.c2():v).b
v=B.d(f,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.h(B.a([new E.a23(v,w,w,w),E.FK(h.length===0?B.d(g,w,w,w,w,w,w,w,w,w,x.d,w,w,w,w,w):new I.a5(new A.lFY(x,e,h,d),w),!1,w,w,w,w)],y.p),C.k,w,C.b,C.j,0,C.c)},
evF(d,e,f,g){var x,w,v,u,t=null,s=d.q(y.D)
s=B.bd(t,t,t,t,t,t,t,t,t,(s==null?C.bt:s).w.I(f),e)
x=d.q(y.I).w
w=B.cY(d)
v=B.S(d,C.z)
v=v==null?t:v.gS()
u=B.cx(t,w,t,t,s,C.W,x,t,v==null?C.w:v,C.Q)
u.jZ(g)
s=u.b
x=s.c
s=s.a.c.gaW()
u.m()
return new B.E(x,s)},
oOR(d,e,f){var x,w,v,u
if(d.length<3)return d
x=Math.abs(d[1].b-d[0].b)
w=x<=0?1:C.q.G(C.i.cc(e/x),1,d.length)
v=B.a([],f.l("o<+(0,r)>"))
for(u=0;u<d.length;++u)if(C.q.a5(u,w)===0)v.push(d[u])
return v},
mYw(d){var x=0,w=B.ar(y.l),v
var $async$mYw=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.nZg(),$async$mYw)
case 3:v=new A.bR_(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mYw,w)},
nkd(d){return Ae.zF(new A.mc2(d),C.ac,null,C.ac,y.H)},
ciS:function ciS(d,e,f){this.c=d
this.d=e
this.a=f},
c_F:function c_F(){var _=this
_.e=_.d=$
_.c=_.a=null},
iEr:function iEr(d){this.a=d},
iEs:function iEs(d){this.a=d},
iF0:function iF0(d){this.a=d},
iF1:function iF1(d){this.a=d},
iJY:function iJY(d){this.a=d},
iJB:function iJB(d,e){this.a=d
this.b=e},
iHS:function iHS(d){this.a=d},
iHH:function iHH(d,e){this.a=d
this.b=e},
iHI:function iHI(d,e){this.a=d
this.b=e},
iHJ:function iHJ(d,e){this.a=d
this.b=e},
iHK:function iHK(d,e){this.a=d
this.b=e},
iHL:function iHL(d,e){this.a=d
this.b=e},
iHM:function iHM(d,e){this.a=d
this.b=e},
iHN:function iHN(d,e){this.a=d
this.b=e},
iHO:function iHO(d,e){this.a=d
this.b=e},
iHQ:function iHQ(d,e){this.a=d
this.b=e},
iHR:function iHR(d,e){this.a=d
this.b=e},
cjN:function cjN(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lzI:function lzI(d){this.a=d},
dtJ:function dtJ(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
kfi:function kfi(d){this.a=d},
kfA:function kfA(d){this.a=d},
jff:function jff(d){this.a=d},
jfe:function jfe(d){this.a=d},
jfd:function jfd(d){this.a=d},
jfc:function jfc(d){this.a=d},
jeR:function jeR(d){this.a=d},
jeQ:function jeQ(d){this.a=d},
jeP:function jeP(d,e){this.a=d
this.b=e},
jeN:function jeN(){},
jeM:function jeM(d,e){this.a=d
this.b=e},
jeL:function jeL(d,e){this.a=d
this.b=e},
jeO:function jeO(d){this.a=d},
jeB:function jeB(d){this.a=d},
jeA:function jeA(d){this.a=d},
jeC:function jeC(d){this.a=d},
jeD:function jeD(d){this.a=d},
jez:function jez(){},
jeE:function jeE(d,e){this.a=d
this.b=e},
jey:function jey(d){this.a=d},
jeF:function jeF(d,e){this.a=d
this.b=e},
jex:function jex(d){this.a=d},
jeG:function jeG(d,e,f){this.a=d
this.b=e
this.c=f},
jeT:function jeT(d,e){this.a=d
this.b=e},
jeU:function jeU(d,e){this.a=d
this.b=e},
jeH:function jeH(d,e){this.a=d
this.b=e},
jes:function jes(d){this.a=d},
jet:function jet(){},
jeu:function jeu(d,e,f){this.a=d
this.b=e
this.c=f},
jer:function jer(d,e,f){this.a=d
this.b=e
this.c=f},
jev:function jev(d,e){this.a=d
this.b=e},
jew:function jew(d,e){this.a=d
this.b=e},
jeq:function jeq(d,e){this.a=d
this.b=e},
jep:function jep(d,e){this.a=d
this.b=e},
jeJ:function jeJ(d){this.a=d},
jeI:function jeI(d,e){this.a=d
this.b=e},
jeK:function jeK(d,e,f){this.a=d
this.b=e
this.c=f},
jfa:function jfa(d){this.a=d},
jeS:function jeS(){},
jfb:function jfb(d){this.a=d},
jf9:function jf9(d,e){this.a=d
this.b=e},
jf5:function jf5(d,e){this.a=d
this.b=e},
jf3:function jf3(d,e,f){this.a=d
this.b=e
this.c=f},
jf_:function jf_(d,e){this.a=d
this.b=e},
jeZ:function jeZ(d,e){this.a=d
this.b=e},
jf0:function jf0(d,e){this.a=d
this.b=e},
jeY:function jeY(d,e){this.a=d
this.b=e},
jf1:function jf1(d,e){this.a=d
this.b=e},
jeX:function jeX(d,e){this.a=d
this.b=e},
jf2:function jf2(d,e){this.a=d
this.b=e},
jeW:function jeW(d,e){this.a=d
this.b=e},
jf8:function jf8(d,e){this.a=d
this.b=e},
jf6:function jf6(d,e){this.a=d
this.b=e},
jf7:function jf7(d,e,f){this.a=d
this.b=e
this.c=f},
jf4:function jf4(d){this.a=d},
m3y:function m3y(d){this.a=d},
mbH:function mbH(d,e){this.a=d
this.b=e},
mbI:function mbI(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mb9:function mb9(d,e){this.a=d
this.b=e},
mba:function mba(d){this.a=d},
lAM:function lAM(d,e){this.a=d
this.b=e},
lAL:function lAL(d,e){this.a=d
this.b=e},
lAn:function lAn(d){this.a=d},
lAo:function lAo(d,e){this.a=d
this.b=e},
lAm:function lAm(d){this.a=d},
lAl:function lAl(d,e){this.a=d
this.b=e},
lAk:function lAk(d){this.a=d},
lAt:function lAt(d){this.a=d},
lAs:function lAs(d,e){this.a=d
this.b=e},
lAr:function lAr(d,e){this.a=d
this.b=e},
lAq:function lAq(d,e){this.a=d
this.b=e},
lAD:function lAD(d){this.a=d},
lAC:function lAC(d){this.a=d},
lAu:function lAu(d){this.a=d},
lAv:function lAv(d){this.a=d},
lAE:function lAE(d){this.a=d},
lAB:function lAB(d,e){this.a=d
this.b=e},
lAF:function lAF(d){this.a=d},
lAA:function lAA(d,e){this.a=d
this.b=e},
lAG:function lAG(d){this.a=d},
lAz:function lAz(d,e){this.a=d
this.b=e},
lAH:function lAH(d){this.a=d},
lAy:function lAy(d,e){this.a=d
this.b=e},
lAI:function lAI(d){this.a=d},
lAx:function lAx(d,e){this.a=d
this.b=e},
lAJ:function lAJ(d){this.a=d},
lAK:function lAK(d){this.a=d},
lAw:function lAw(d,e){this.a=d
this.b=e},
aTO:function aTO(d,e){this.c=d
this.a=e},
c07:function c07(){this.d=$
this.c=this.a=null},
iO0:function iO0(d){this.a=d},
iNL:function iNL(d){this.a=d},
iNc:function iNc(d,e){this.a=d
this.b=e},
iNM:function iNM(d){this.a=d},
iNb:function iNb(d,e){this.a=d
this.b=e},
iNN:function iNN(d){this.a=d},
iNa:function iNa(d,e){this.a=d
this.b=e},
lNJ:function lNJ(d){this.a=d},
lMK:function lMK(d){this.a=d},
lMn:function lMn(){},
lMo:function lMo(d){this.a=d},
lMp:function lMp(d,e){this.a=d
this.b=e},
lMq:function lMq(d){this.a=d},
lMU:function lMU(){},
lHR:function lHR(d){this.a=d},
lHT:function lHT(d,e,f){this.a=d
this.b=e
this.c=f},
lHV:function lHV(d,e){this.a=d
this.b=e},
lHU:function lHU(d,e){this.a=d
this.b=e},
lHW:function lHW(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lHS:function lHS(d){this.a=d},
lEU:function lEU(d,e){this.a=d
this.b=e},
lET:function lET(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lFY:function lFY(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lFZ:function lFZ(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lG_:function lG_(){},
cjQ:function cjQ(d,e,f){this.c=d
this.d=e
this.a=f},
ekF:function ekF(d,e){var _=this
_.d=$
_.cp$=d
_.al$=e
_.c=_.a=null},
eoG:function eoG(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
lUT:function lUT(d){this.a=d},
lUR:function lUR(d,e){this.a=d
this.b=e},
lUM:function lUM(d,e,f){this.a=d
this.b=e
this.c=f},
lUN:function lUN(){},
lUO:function lUO(d,e){this.a=d
this.b=e},
lUP:function lUP(){},
lUQ:function lUQ(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
dr3:function dr3(d,e,f){this.c=d
this.d=e
this.a=f},
iwD:function iwD(d){this.a=d},
iwu:function iwu(){},
iwv:function iwv(d,e){this.a=d
this.b=e},
iww:function iww(){},
iwx:function iwx(){},
iwC:function iwC(d){this.a=d},
iwy:function iwy(d,e,f){this.a=d
this.b=e
this.c=f},
iwz:function iwz(){},
iwB:function iwB(d,e){this.a=d
this.b=e},
iwA:function iwA(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l
_.y=m
_.z=n
_.Q=o
_.as=p},
brq:function brq(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m_u:function m_u(){},
m_c:function m_c(d){this.a=d},
lZV:function lZV(d){this.a=d},
lZW:function lZW(d){this.a=d},
lZX:function lZX(d){this.a=d},
m0a:function m0a(d,e){this.a=d
this.b=e},
lYO:function lYO(d){this.a=d},
lYz:function lYz(d){this.a=d},
lXl:function lXl(d){this.a=d},
lXj:function lXj(d){this.a=d},
lXk:function lXk(d){this.a=d},
lXm:function lXm(d,e,f){this.a=d
this.b=e
this.c=f},
bR_:function bR_(d,e){this.c=d
this.a=e},
d8w:function d8w(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
hIo:function hIo(d){this.a=d},
hIq:function hIq(d){this.a=d},
hIA:function hIA(d){this.a=d},
hI4:function hI4(d){this.a=d},
hHL:function hHL(d){this.a=d},
hI5:function hI5(d){this.a=d},
hHK:function hHK(d){this.a=d},
hI3:function hI3(d,e){this.a=d
this.b=e},
hHM:function hHM(d){this.a=d},
hHN:function hHN(d){this.a=d},
mc2:function mc2(d){this.a=d},
cm1:function cm1(d,e){this.c=d
this.a=e},
cqi:function cqi(){},
aXT(d,e,f,g){return new E.QI(d,g,e,f,null)},
n6Z(d,e,f,g,h,i,j){return new E.QJ(g,i,j,d,h,!0,e,null,null,f,null)}},Aa,I,A_,Ab,T,V,Ac,Ad,Ae,G,D,O,Af,L,Ag,U,A0,Ah,Ai,P,H,E,A1,Aj,W,Q,Ak,A2,Al,Am,X,An,A3,Ao,Ap,Aq,Y,Ar,A4,As,Z,N,At,Au,Av,R,S,A5,Aw,Ax,Ay,Az,AA,AB,AC,AD,AE,AF,AG,AH,AI,AJ,A6,AK,A7,AL,K,AM,F,M,AN,AO,AP,AQ,AR,AS,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,B3,B4,B5,B6,A8,A9
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[31],A)
Aa=c[371]
I=c[361]
A_=c[614]
Ab=c[1001]
T=c[360]
V=c[456]
Ac=c[769]
Ad=c[1011]
Ae=c[354]
G=c[990]
D=c[245]
O=c[240]
Af=c[185]
L=c[989]
Ag=c[389]
U=c[192]
A0=c[279]
Ah=c[386]
Ai=c[221]
P=c[330]
H=c[986]
E=c[57]
A1=c[519]
Aj=c[314]
W=c[352]
Q=c[220]
Ak=c[992]
A2=c[284]
Al=c[991]
Am=c[178]
X=c[210]
An=c[1021]
A3=c[692]
Ao=c[355]
Ap=c[1018]
Aq=c[1019]
Y=c[1020]
Ar=c[1003]
A4=c[1015]
As=c[942]
Z=c[366]
N=c[347]
At=c[997]
Au=c[171]
Av=c[900]
R=c[329]
S=c[372]
A5=c[75]
Aw=c[217]
Ax=c[1017]
Ay=c[995]
Az=c[993]
AA=c[994]
AB=c[725]
AC=c[996]
AD=c[1007]
AE=c[254]
AF=c[1012]
AG=c[894]
AH=c[263]
AI=c[1010]
AJ=c[624]
A6=c[308]
AK=c[1009]
A7=c[1002]
AL=c[209]
K=c[364]
AM=c[302]
F=c[359]
M=c[381]
AN=c[117]
AO=c[275]
AP=c[236]
AQ=c[1013]
AR=c[1014]
AS=c[228]
AT=c[1008]
AU=c[432]
AV=c[1016]
AW=c[201]
AX=c[335]
AY=c[1004]
AZ=c[1005]
B_=c[1006]
B0=c[465]
B1=c[711]
B2=c[999]
B3=c[513]
B4=c[998]
B5=c[637]
B6=c[1000]
A8=c[311]
A9=c[383]
A.aXJ.prototype={
h(d){var x,w=this,v=null,u=E.c5(d)
if(u==null)u=$.c2()
x=u.a
return P.qA(!1,w.c,v,new A.eyB(w,u,x),new A.eyC(w),v,new A.eyD(u,x),new A.eyE(w),new A.eyF(),320,v,v,v,v)}}
A.ciS.prototype={
p(){return new A.c_F()}}
A.c_F.prototype={
aL(){var x,w,v,u,t,s=this
s.aP()
x=s.a.c.a.c
w=x.as
v=w==null?null:w.b
w=v==null
if(w)u=""
else{u=x.b.b
u=D.aW(v.b,u)}t=$.a4()
s.d!==$&&B.dY()
s.d=new F.cC(new B.dE(u,C.cK,C.bF),t)
if(w)x=""
else{x=x.b.b
x=D.aW(v.c,x)}s.e!==$&&B.dY()
s.e=new F.cC(new B.dE(x,C.cK,C.bF),t)},
m(){var x,w=this.d
w===$&&B.q()
x=$.a4()
w.k1$=x
w.id$=0
w=this.e
w===$&&B.q()
w.k1$=x
w.id$=0
this.R()},
ciq(){var x=this,w=null,v=x.a
if(v.c.a.c.jG(v.d).length===0)return E.btZ(w,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qJ(v.c.a.c,v.d,new A.iEr(x),new A.iEs(x),L.lt,w)},
b6_(){return new AL.t7(new A.iF0(this),new A.iF1(this),null)},
cd(){var x=0,w=B.ar(y.H),v=this
var $async$cd=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cG(),$async$cd)
case 2:if(e&&v.c!=null)v.a.c.a.c.fh(null)
return B.ap(null,w)}})
return B.aq($async$cd,w)},
h(d){return new B.bv(new A.iJY(this),null,this.a.c.a.c,null)}}
A.cjN.prototype={
h(d){var x=null,w=this.c,v=this.d
return B.h(B.a([new E.MZ(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,x,x),E.nqT(new A.lzI(this),w,new N.ew(C.q.cs(v,60),C.q.a5(v,60),0))],y.p),C.v,x,C.b,C.j,5,C.c)}}
A.dtJ.prototype={
h(d){var x=this.d.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.b,u=B.U(2020,1,1,0,0,0,0),t=B.U(2040,12,31,0,0,0,0)
return E.nqB($.dn(),this.e,u,x,t,w.gqG(),v.f)}}
A.aTO.prototype={
p(){return new A.c07()}}
A.c07.prototype={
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
h(d){return new B.bv(new A.iO0(this),null,this.gc_(),null)}}
A.cjQ.prototype={
p(){return new A.ekF(null,null)}}
A.ekF.prototype={
grA(){var x,w=this,v=w.d
if(v===$){x=B.cS(null,null,0,null,1,1,w)
w.d!==$&&B.aK()
w.d=x
v=x}return v},
an(d){var x,w,v=this
v.ar(d)
if(v.a.c!=d.c){x=v.c
x.toString
x=N.bS(x)===K.ab}else x=!1
if(x){x=v.grA()
x.st(0.35)
w=v.c
w.toString
w=E.c5(w);(w==null?$.c2():w).z.d.aB0(x,1)}},
h(d){return new B.df(this.grA(),!1,this.a.d,null)},
m(){this.grA().m()
this.bxS()}}
A.eoG.prototype={
h(d){return new I.a5(new A.lUT(this),null)},
cir(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h="Open tasks",g="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",f="Offene Aufgaben",e="Hours this week",d="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",a0="Stunden diese Woche",a1=E.c5(a2)
if(a1==null)a1=$.c2()
x=a1.b
w=a1.a.k2
v=x.a.u(w)
u=j.c
t=u.aX(j.e)
s=(a3.b-10)/2
r=s>=150?16:10
q=s-2*r
p=u.dI(j.d)
o=x.r.u(w)
x=y.s
w=y.Z
n=new B.b2(B.a([u.j(h,g,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",f),u.j(e,d,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",a0)],x),new A.lUM(a2,o,q),w).bT(0,new A.lUN())
m=B.a([p],x)
C.d.D(m,B.a(t.split(" "),x))
l=new B.b2(m,new A.lUO(a2,v),w).bT(0,new A.lUP())
x=new A.lUQ(a1,r,n,o,q>l?q:l,v)
k=new A.dr3(u,j.f,i)
w=y.p
w=B.a([R.lT(i,B.a([new R.fu(i,i,B.a([x.$3("tasks",u.j(h,g,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",f),p),A1.iF,new A5.aOP(S.m5,x.$3("hours",u.j(e,d,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",a0),t),i)],w))],y.S),G.e3X,S.dC,S.a0p)],w)
if(a3.d<1/0)w.push(F.R(k,1))
else{x=B.S(a2,C.z)
x=x==null?i:x.gS()
w.push(new B.u(i,108*C.i.G((x==null?C.w:x).Z(1),1,2),k,i))}return B.h(w,C.k,i,C.b,C.j,10,C.c)}}
A.dr3.prototype={
h(d){return new I.a5(new A.iwD(this),null)},
cip(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1=this,a2=null,a3=E.c5(a4)
if(a3==null)a3=$.c2()
x=a3.a
w=x.k2
v=x.k1
u=x.cy
if(v.cN()>0.4)u=Au.rK(u,B.a([v],y.bT),3)
t=a3.b.r.u(w.C(0.78))
v=$.dn()
s=B.U(B.an(v),B.av(v),B.aF(v)+(1-B.b5(v)),0,0,0,0)
v=B.a([],y.g)
for(r=0;r<7;++r)v.push(B.U(B.an(s),B.av(s),B.aF(s)+r,0,0,0,0))
q=C.d.ei(v,new A.iwu())
p=a1.c
o=y.cd
n=o.l("cp.E")
m=B.aL(new B.b2(v,p.gcLp(),o),n)
l=new B.b2(m,new A.iwv(a4,t),B.aM(m).l("b2<1,r>")).bT(0,new A.iww())
k=A.evF(a4,p.dI(0),t,1/0).b
j=a1.d
i=C.d.aM(j,0,new A.iwx())
h=new A.iwC(a1)
g=N.Ts(1,!0,i/60,0,0,a5).C6(N.T(a4),a5)
f=new B.b2(g,new A.iwy(a4,h,t),B.aM(g).l("b2<1,r>")).bT(0,new A.iwz())+8
g=p.j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche")
o=B.aL(new B.b2(v,p.gcLl(),o),n)
p=p.j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")
n=B.a([],y.e)
for(j=I.a_(j,0,y.bL),e=J.P(j.a),j=j.b,d=new I.a0(e,j);d.B();){a0=d.c
a0=a0>=0?new B.v(j+a0,e.gF()):B.M(B.Z())
n.push(new N.cF(a0.a,a0.b/60))}return N.kS(!1,new A.iwA(a1,x,i,k,t,w,f,q,u,l,m,v,a3),o,C.y,a2,new A.iwB(a1,v),h,K.bI,a2,a2,a2,new B.af(12+f,10+k/2,12,12+k),K.hi,g,a2,B.a([new N.de(p,n)],y.aa),a5,a2,K.eP,!0,a2)}}
A.brq.prototype={
gfi(){var x=this.d
return x===$?this.d=Af.zI(new A.m_u()):x},
m(){var x=this.f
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
return B.ae(E.n_d(new A.m_c(r),p,y.y),$async$cG)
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
bv(d){return this.bmy(d)},
bmy(d){var x=0,w=B.ar(y.H),v,u=this,t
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
dt(d){return this.cHa(d)},
cHa(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$dt=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:t=u.a.c.as
t=t==null?null:t.b.a
if(t===d.a){x=1
break}x=3
return B.ae(u.cG(),$async$dt)
case 3:if(f&&u.c!=null)u.a.c.fh(d)
case 1:return B.ap(v,w)}})
return B.aq($async$dt,w)},
UT(){var x=this,w=x.a.c,v=!1
if(w.f)if(w.r===H.d7){w=w.as
w=(w==null?null:w.ghT())===!0&&x.a.c.jz()}else w=v
else w=v
if(w){Ai.wp()
w=x.gfi()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.n_i(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
ec(){var x=0,w=B.ar(y.H),v=this,u
var $async$ec=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.bv(H.bj),$async$ec)
case 2:if(v.c!=null&&v.a.c.r===H.bj){u=v.a.c
u.fe(H.bj)
u.CW=0
u.W()}return B.ap(null,w)}})
return B.aq($async$ec,w)},
i5(){var x,w,v,u,t,s,r,q=this,p=null,o=q.a.c
if(!o.f||q.r||o.CW!=null)return
x=q.c
x.toString
o=new D.e(o.b.b).j("Find a command","\u0627\u0628\u062d\u062b \u0639\u0646 \u0623\u0645\u0631","\u30b3\u30de\u30f3\u30c9\u3092\u691c\u7d22","Befehl suchen")
w=B.a([],y.c)
for(v=0;v<4;++v){u=H.bJ[v]
t=new D.e(q.a.c.b.b)
w.push(new P.bV([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.m0a(q,u),p,C.ap,p,!0,p))}w.push(new P.bV(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.nQm(q),p,C.ap,p,!0,p))
w.push(new P.bV(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.gip(),p,C.ap,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=U.et()
w.push(new P.bV(t,p,p,q.gUS(),p,C.ap,A0.ie(s,new B.cG(C.cT,!U.et(),!1,!1,r,C.aO),!0),!0,p))}E.o4b(w,x,o)},
Tj(d,e,f){var x=null
return E.nqU(E.K7(B.b6(d,x,x,x,x,x,x,x,x,x,x,17,x,x),f,x,e,x),e)},
gxa(){var x,w,v,u=this,t="Commands",s=u.c
s.toString
s=B.a2(s,C.aa,y.w).w
x=u.gkT()
w=u.a
if(s.a.a<600)s=u.Tj(A_.h3,new D.e(w.c.b.b).j(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),x)
else{s=new D.e(w.c.b.b).j(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=U.et()
x=u.Tj(Al.r6,s+"  "+A0.ie(w,new B.cG(C.f8,!U.et(),!1,!1,v,C.aO),!0),x)
s=x}return s},
jS(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=r.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
v=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=E.nqM(B.a([E.jw(B.d(new D.e(x).j("Retry","\u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u0645\u062d\u0627\u0648\u0644\u0629","\u518d\u8a66\u884c","Erneut versuchen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s,!1,s,r.gdU())],y.p),v,Z.ail,w)
r=w
break
case 0:r=new D.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
u=J.kz(5,y.l)
for(t=0;t<5;++t)u[t]=G.b8O
r=B.J(s,s,s,E.FK(B.h(u,C.h,s,C.b,C.j,12,C.c),!1,s,s,s,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bv(new A.lYO(this),null,this.a.c,null)},
cis(d){var x,w,v,u,t=this,s=null,r=t.a.c.as,q=B.a([],y.T)
for(x=0;x<4;++x){w=H.bJ[x]
v=new D.e(t.a.c.b.b)
u=w.a
q.push(new N.dU([v.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),v.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),v.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),v.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],new B.c4(G.dOM[u],s,s,s,s,s,s,s,s,s,s,s,s,s),s,!0,s))}v=t.a.c.r
return AX.ur(B.J(s,s,s,d,!0,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s),new A.lXj(t),q,!1,s,s,s,new A.lXk(t),s,new A.lXl(t),v.a,r==null)}}
A.bR_.prototype={
p(){return new A.d8w(new B.al(null,y.t))}}
A.d8w.prototype={
gfz(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oG()
w=O.uy(x,v.a.c,$.oac())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfz().m()
this.R()},
h(d){return new B.bv(new A.hIo(this),null,this.gfz().b,null)}}
A.cm1.prototype={
p(){var x=null,w=y.z
return new A.brq(new B.al(x,y.bs),new F.cC(M.bw,$.a4()),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.cqi.prototype={
m(){var x=this,w=x.al$
if(w!=null)w.a4(x.gd1())
x.al$=null
x.R()},
bC(){this.bQ()
this.bR()
this.d2()}}
var z=a.updateTypes(["~(k0)","A(ha)","~()","bX<~>()","~(eS)","a5()","a21(c)","abl(c,ck)","~(ew)","ka<l>(c,D)","abs<~>(b(c))","QI(c)","a0U(c,b?)","bv(c,e0)","abq(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","aXP(c)","fg(c)","eH(c,D)","~(el)","~(ek)","hv(c,D)","hv(c)","b8(c,cC,~()?)","aTO(c)","CN(c,bV,Y<V>)","ho(c,b?)","~(ef)","l(r,ff)","aXJ(c)","b(x,K8)","r(eW)","kh(c,eN)","~(en)","a27(b)","n(c,dU,hL)","b(c,hH)","x(vK)","abj(c,b?)","a26(dC)","k9<a8?>(c,b?)"])
A.eyF.prototype={
$3(d,e,f){return B.h(B.a([e,Ah.ar,f],y.p),C.k,null,C.b,C.f,0,C.c)},
$S:123}
A.eyC.prototype={
$2(d,e){return new B.bv(new A.eyA(this.a,e),null,e.b,null)},
$S:z+13}
A.eyA.prototype={
$2(d,e){return new E.a0U(this.b,this.a.e,null)},
$S:z+12}
A.eyD.prototype={
$2(d,e){var x=null
return new B.n(Ag.a6I,B.d(N.dQ(e,B.cY(d)),x,x,x,x,x,x,e,x,x,this.a.b.r.u(this.b.as),x,x,x,x,x),x)},
$S:97}
A.eyB.prototype={
$1(d){var x=null,w=this.b,v=w.c
return new B.u(x,48+v.b*v.c,B.Q(B.d(this.a.f,x,x,x,x,x,x,x,x,x,w.b.d.u(this.c.as),x,x,x,x,x),x,x),x)},
$S:65}
A.eyE.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=e.r
v=v==null?x:new E.aXQ(v,x)
return E.QH(e.w,!1,w,x,f,x,v)},
$S:z+24}
A.iEr.prototype={
$2(d,e){var x=null,w=this.a.a.c.c
w.toString
w=E.c5(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.c2():w).b.r,C.a1,x,x,x,x)},
$S:59}
A.iEs.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?K.cf:K.eZ
x=v.cW(x)
v=t[0]
return E.ocO(null,e.c,x,w,t[3],u,v)},
$S:z+14}
A.iF0.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mk(x.d,d)},
$S:1}
A.iF1.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c,s=t.a.c.b.b
return F.C(B.a([F.R(E.a24(x,!1,e,!0,x,x,x,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),t.Tj(Ac.kZ,new D.e(s).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),f)],y.p),C.cl,x,C.b,C.j,10,x,x)},
$S:z+22}
A.iJY.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bv(new A.iJB(x,v),null,v,null)},
$S:12}
A.iJB.prototype={
$2(b3,b4){var x,w,v,u,t,s,r,q,p,o=null,n="Estimate (minutes)",m="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",l="Sch\xe4tzung (Minuten)",k="Priority",j="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",i="Priorit\xe4t",h="Erledigt",g="Reminder",f="Erinnerung",e=this.b,d=e.b,a0=this.a,a1=d.a,a2=a0.a.c.a.c.jG(a1),a3=a0.a.c.a.c.x===H.h7,a4=B.a2(b3,C.aa,y.w).w.a.a>=600,a5=e.c?e.jl(new D.e(a0.a.c.a.c.b.b)):C.dE,a6=a0.a.c.a.c,a7=a6.b.b,a8=E.aXF(C.aC,a0.giv(),B.d(new D.e(a7).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)),a9=a3&&!a4?a0.b6_():o,b0=a6.x,b1=y.R,b2=y.p
b0=B.a([E.n70(!0,a6.gV9(),o,B.a([new E.qQ(H.xY,B.d(new D.e(a7).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),b1),new E.qQ(H.h7,B.d(new D.e(a7).pJ(a2.length),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),b1)],y.B),b0,y.aC)],b2)
if(a3){e=B.a([a0.ciq()],b2)
if(a4)e.push(a0.b6_())
C.d.D(b0,e)}else{a6=a0.a.c.c
a6.toString
a6=E.c5(a6)
a1=B.d(a1,o,o,o,o,o,o,o,o,o,(a6==null?$.c2():a6).b.r,o,o,o,o,o)
a6=new D.e(a0.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
a7=a0.d
a7===$&&B.q()
a6=E.a24(o,!1,a7,!0,o,a5.v(0,"title"),o,o,o,o,o,o,a6,o,1,o,!1,new A.iHH(a0,e),o,o,o,o,o)
a7=a0.a.c.a.c.b.b
b1=new D.e(a7).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
x=a0.e
x===$&&B.q()
b1=E.a24(o,!1,x,!0,o,o,o,o,o,o,o,o,b1,o,8,3,!1,new A.iHI(a0,e),o,o,o,o,o)
a7=new D.e(a7).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
x=y.s
w=B.a([],x)
for(v=0;v<3;++v)w.push(H.bh[v].a)
u=a0.a.c.a.c
t=y.N
w=E.n6S(u.gkX(),o,o,a7,new A.iHJ(e,d),w,!0,d.d,t)
u=u.b.b
a7=new D.e(u).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=new D.e(u).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=B.a([],x)
for(v=0;v<5;++v)x.push(H.bS[v].a)
s=a0.a.c.a.c
t=E.FK(B.h(B.a([a1,a6,b1,w,E.n6S(s.gkU(),new D.e(s.b.b).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder"),u,a7,new A.iHK(e,d),x,!0,d.e,t)],b2),C.k,o,C.b,C.j,13,C.c),!1,o,o,o,o)
x=a0.a.c.a.c.b.b
a7=a5.v(0,"due")
u=new D.e(a0.a.c.a.c.b.b).j(n,m,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",l)
s=a5.v(0,"estimate")
w=C.q.G(d.r,5,480)
b1=a0.a.c.a.c.b.b
a6=new D.e(b1).j(n,m,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",l)
u=E.n6T(E.nqN(new D.e(b1).j("Decrease","\u062a\u0642\u0644\u064a\u0644","\u6e1b\u3089\u3059","Verringern"),new D.e(b1).j("Increase","\u0632\u064a\u0627\u062f\u0629","\u5897\u3084\u3059","Erh\xf6hen"),480,5,new A.iHL(e,d),a6,5,w),s,o,u)
s=B.d(new D.e(b1).j(k,j,"\u512a\u5148\u5ea6",i),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
b1=new D.e(b1).j(k,j,"\u512a\u5148\u5ea6",i)
w=B.a([],y._)
for(a1=y.M,v=0;v<3;++v){r=L.j3[v]
a6=new D.e(a0.a.c.a.c.b.b)
w.push(new E.qQ(r,new B.N([a6.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),a6.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),a6.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][r.a],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),a1))}a1=E.eAn(!0,new A.iHM(e,d),w,b1,d.w,y.aw)
a6=B.d(new D.e(a0.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
b1=B.a([],b2)
for(w=d.x.a,v=0;v<3;++v){q=H.hQ[v]
p=new D.e(a0.a.c.a.c.b.b)
b1.push(new E.abk(new B.N([p.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),p.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),p.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][q.a],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),w.k(0,q),new A.iHN(e,q),o,o,o))}a1=E.FK(B.h(B.a([new A.dtJ(e,new D.e(x),a7,o),u,new E.MZ(s,!0,o,o),a1,new E.MZ(a6,!0,o,o),A6.i3(b1,M.av,8,8)],b2),C.k,o,C.b,C.j,10,C.c),!1,o,o,o,o)
a6=a0.a.c.a.c.b.b
a7=d.z
a6=B.a([E.HO(!1,o,o,o,!1,o,o,o,B.d(new D.e(a6).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",h),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),E.csE(new A.iHO(e,d),new D.e(a6).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",h),!1,d.y)),E.HO(!1,o,o,o,!1,o,o,o,B.d(new D.e(a6).j(g,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",f),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),E.nqR(new A.iHQ(e,d),new D.e(a6).j(g,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",f),a7))],b2)
if(a7)a6.push(new B.n(A3.f3,new A.cjN(new D.e(a0.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),d.Q,new A.iHR(e,d),o),o))
a6=E.WN(a6,o,o,o)
e=e.ghT()?a0.a.c.gUS():o
C.d.D(b0,B.a([t,a1,a6,B.h(B.a([new B.a7(C.aK,o,o,E.HN(!1,B.d(new D.e(a0.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,e),o),G.fch],b2),C.k,o,C.b,C.j,0,C.c)],b2))}return F.pL(!1,A.aXT(B.h(b0,C.k,o,C.b,C.j,14,C.c),a9,!0,a8),new A.iHS(a0),y.cM)},
$S:z+39}
A.iHS.prototype={
$2(d,e){if(!d)this.a.cd()},
$S:86}
A.iHH.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHI.prototype={
$1(d){return this.b.oP(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iHJ.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:1}
A.iHK.prototype={
$1(d){var x=this.a
x.b=this.b.oy(d)
x.W()
return null},
$S:1}
A.iHL.prototype={
$1(d){var x=this.a
x.b=this.b.oz(d)
x.W()
return null},
$S:2}
A.iHM.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:z+32}
A.iHN.prototype={
$1(d){return this.a.n8(this.b)},
$S:3}
A.iHO.prototype={
$1(d){var x=this.a
x.b=this.b.n_(d===!0)
x.W()
return null},
$S:23}
A.iHQ.prototype={
$1(d){var x=this.a
x.b=this.b.ng(d)
x.W()
return null},
$S:3}
A.iHR.prototype={
$1(d){var x=this.a
x.b=this.b.oE(d)
x.W()
return null},
$S:2}
A.lzI.prototype={
$1(d){return this.a.e.$1(d.a*60+d.b)},
$S:z+8}
A.kfi.prototype={
$1(d){var x=null,w=this.a
return B.d(w.toUpperCase(),x,x,3,x,x,x,w,x,x,x,x,x,x,x,x)},
$S:37}
A.kfA.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d))},
$S:4}
A.jff.prototype={
$1(d){var x=this.a.e.gbc()
return x==null?null:x.iT()},
$S:96}
A.jfe.prototype={
$1(d){return A.nkd(new A.jfd(this.a))},
$S:106}
A.jfd.prototype={
$1(d){var x=this.a
return new B.bv(new A.jfc(x),null,x.a.c,null)},
$S:137}
A.jfc.prototype={
$2(d,e){return A.ouA(this.a,d)},
$S:12}
A.jeR.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vX(new A.jeM(w,x),new A.jeN(),new A.jeO(w),new A.jeP(w,x),458,new A.jeQ(w),v,null,y.N)},
$S:z+9}
A.jeQ.prototype={
$1(d){if(d==null)this.a.a.c.fh(null)},
$S:61}
A.jeP.prototype={
$1(d){var x=this.a
return x.gfi().rB(A.ouy(x),this.b)},
$S:7}
A.jeN.prototype={
$1(d){return E.n6X(d,null,y.H)},
$S:z+10}
A.jeM.prototype={
$2(d,e){var x=this.a
return x.gfi().rn(new I.a5(new A.jeL(x,e),null),this.b)},
$S:89}
A.jeL.prototype={
$2(d,e){if(e.b<96)return C.an
return new A.ciS(this.a,this.b,null)},
$S:10}
A.jeO.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.aXF(C.aC,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.aXT(A.oFQ(AO.oY(E.btZ(w,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x),!1,!1,!1,u)),w,!1,t)},
$S:z+11}
A.jeB.prototype={
$1(d){var x=this.a.a.c
new A.jeA(d).$1(x.c)
x.W()
return null},
$S:1}
A.jeA.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.jeC.prototype={
$0(){return this.a.a.c.oW()},
$S:0}
A.jeD.prototype={
$0(){var x=this.a.a.c
new A.jez().$1(x.c)
x.W()
return null},
$S:0}
A.jez.prototype={
$1(d){return d.a=L.fl},
$S:z+0}
A.jeE.prototype={
$0(){var x=this.a.a.c
new A.jey(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.jey.prototype={
$1(d){var x=B.aR(d.d,y.N)
x.az(0,this.a)
return d.d=x},
$S:z+0}
A.jeF.prototype={
$0(){var x=this.a.a.c
new A.jex(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.jex.prototype={
$1(d){var x=B.aR(d.e,y.N)
x.az(0,this.a)
return d.e=x},
$S:z+0}
A.jeG.prototype={
$0(){var x,w,v,u,t,s=this,r=null,q=s.a,p=q.length
if(p===0){q=s.b
p=s.c
x=p.a
if(q){w=new D.e(x.c.b.b).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
v=w
w=x
x=v}else{w=new D.e(x.c.b.b).j("No tasks here","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0647\u0646\u0627","\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgaben")
v=w
w=x
x=v}x=B.d(x,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=w.c
u=B.d(q?new D.e(w.b.b).j("Try a different search or clear your filters.","\u063a\u064a\u0651\u0631 \u0639\u0628\u0627\u0631\u0629 \u0627\u0644\u0628\u062d\u062b \u0623\u0648 \u0627\u0645\u0633\u062d \u0639\u0648\u0627\u0645\u0644 \u0627\u0644\u062a\u0635\u0641\u064a\u0629.","\u691c\u7d22\u8a9e\u3092\u5909\u3048\u308b\u304b\u3001\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664\u3057\u3066\u304f\u3060\u3055\u3044\u3002","Versuche einen anderen Suchbegriff oder setze die Filter zur\xfcck."):new D.e(w.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
if(q){q=A.ouD(p)
q=E.jw(B.d(new D.e(w.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q)}else q=r
x=E.btZ(q,u,x)
q=x}else{x=s.c
p=B.d(new D.e(x.a.c.b.b).oj(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.H)(q),++t)w.push(A.ouB(x,q[t]))
q=E.WN(w,p,r,r)}return q},
$S:289}
A.jeT.prototype={
$1(d){return this.a.a.c.mz(this.b.a)},
$S:23}
A.jeU.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mz(v.a):x.dt(v)},
$S:0}
A.jeH.prototype={
$2(d,e){var x=this.a.a.c.b.b,w=new D.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=x===H.ao?"\u060c ":" \xb7 "
return E.K7(G.dCc,e.e,null,w+x+this.b.gcL(0),null)},
$S:z+7}
A.jes.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.jet.prototype={
$1(d){return d.y},
$S:z+1}
A.jeu.prototype={
$0(){var x=this.a,w=this.b
return A.c49(x,w,new A.jer(x,w,this.c))},
$S:0}
A.jer.prototype={
$0(){return this.a.a.c.iP(this.b,!this.c)},
$S:0}
A.jev.prototype={
$0(){return A.dF9(this.a,this.b)},
$S:0}
A.jew.prototype={
$0(){var x=this.a,w=this.b
return A.c49(x,w,new A.jeq(x,w))},
$S:0}
A.jeq.prototype={
$0(){var x=this.a,w=x.a.c.oH(this.b),v=x.gfi(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.n_i(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.jep(x,w))},
$S:0}
A.jep.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oR(this.b)
x.z=w.giV()
x.W()
return null},
$S:0}
A.jeJ.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bh[w]
t.push(new E.abn(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,u,new A.jeI(d,v),!1,u,!1,u,u))}return E.WN(t,u,u,u)},
$S:z+15}
A.jeI.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.jeK.prototype={
$0(){return this.a.a.c.ow(this.b,this.c)},
$S:0}
A.jfa.prototype={
$0(){return A.nLV(this.a)},
$S:0}
A.jeS.prototype={
$1(d){return d.lm()},
$S:z+0}
A.jfb.prototype={
$0(){return A.jeV(this.a)},
$S:9}
A.jf9.prototype={
$1(d){return new AE.fg(new A.jf5(this.a,this.b),null)},
$S:z+16}
A.jf5.prototype={
$2(d,e){return B.h(B.a([new I.a5(new A.jf3(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.j,12,C.c)},
$S:126}
A.jf3.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gS()
w=e.b/(x==null?C.w:x).Z(1)>=350}else w=!1
v=e.b
if(w)v=(v-16)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.j)
for(q=y.J,p=0;p<3;++p){o=L.iV[p]
n=new D.e(x.a.c.b.b)
r.push(new E.qm(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.aXV(r,u,new A.jf_(t,q),s,y.b3)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.d)
for(m=y.u,p=0;p<3;++p){o=L.iZ[p]
l=new D.e(x.a.c.b.b)
n.push(new E.qm(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.aXV(n,u,new A.jf0(t,q),r,y.cL)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=E.n6R(j,j,l.gkX(),r,new A.jf1(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bS[p].a)
return F.bc(M.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n6R(j,j,x.a.c.gkU(),l,new A.jf2(t,q),n,j,t.d,k),j)],y.p),M.av,C.y,M.L,16,16,j)},
$S:z+17}
A.jf_.prototype={
$1(d){return this.b.$1(new A.jeZ(this.a,d))},
$S:z+18}
A.jeZ.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.jf0.prototype={
$1(d){return this.b.$1(new A.jeY(this.a,d))},
$S:z+19}
A.jeY.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.jf1.prototype={
$1(d){return this.b.$1(new A.jeX(this.a,d))},
$S:17}
A.jeX.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.jf2.prototype={
$1(d){return this.b.$1(new A.jeW(this.a,d))},
$S:17}
A.jeW.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.jf8.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.eyn(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.jf6(w,d)),E.HN(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.jf7(this.a,w,d))],y.p)},
$S:195}
A.jf6.prototype={
$0(){A.nLV(this.a)
this.b.$0()},
$S:0}
A.jf7.prototype={
$0(){var x=this.b.a.c
new A.jf4(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.jf4.prototype={
$1(d){var x=this.a
d.a=x.a
d.d=x.c
d.e=x.d
d.b=x.b},
$S:z+0}
A.m3y.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.D(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.x)},
$S:z+20}
A.mbH.prototype={
$1(d){return this.a.aQ(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mbI.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mb9(d,u.e))
if(r==null)r=C.aC
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cv(r)
if(v.gaf(r)>1)C.d.D(w,v.qe(r,v.gaf(r)-1))
w.push(E.jw(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,new A.mba(d)))
if(v.gf9(r))w.push(v.gb5(r))
return F.a3(E.ez0(w,x,s),C.m,t,C.u,t,t,t,t,t,t,!1,C.x)},
$S:z+21}
A.mb9.prototype={
$1(d){B.aB(this.a,!1).aQ(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mba.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lAM.prototype={
$0(){return new I.a5(new A.lAL(this.a,this.b),null)},
$S:z+5}
A.lAL.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a,n=o.a.c,m=new D.e(n.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),l=this.b,k=B.a([],y.W)
for(x=y.i,w=0;w<2;++w){v=Ak.eL[w]
u=new D.e(o.a.c.b.b)
k.push(new E.qQ(v,new B.N([u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),x))}t=E.n70(!p,n.gVa(),m,k,l,y.aG)
n=y.p
m=B.a([],n)
if(p)m.push(F.C(B.a([t,new B.u(300,r,A.nQl(o),r)],n),C.h,r,C.cU,C.j,0,r,r))
else C.d.D(m,B.a([t,A.nQl(o)],n))
switch(l.a){case 0:q=A.oBn(o)
o=A.oBm(o,p)
q=p?F.C(B.a([F.R(q,5),F.R(o,6)],n),C.v,r,C.b,C.j,20,r,r):B.h(B.a([q,o],n),C.k,r,C.b,C.j,16,C.c)
break
case 1:q=p?(q-20)/2:r
s=A.owA(o)
if(q==null){q=B.a([new X.hI(A.nOa(o),150,12,r),A.nNP(o)],n)
if(s!=null)q.push(s)
q.push(A.nNw(o,220))}else{l=B.aL(A.nOa(o),y.l)
if(s!=null)l.push(s)
q=B.a([new X.hI(l,150,12,r),new X.hI(B.a([A.nNP(o),A.nNw(o,Math.max(220,q*7/12-52))],n),300,20,r)],n)}q=B.h(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}m.push(q)
return B.h(m,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.lAn.prototype={
$3(d,e,f){var x=this.a
return F.e8(x.Tj(d,e,new A.lAo(x,f)),C.eF)},
$S:1161}
A.lAo.prototype={
$0(){return this.a.a.c.jW(this.b)},
$S:0}
A.lAm.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:4}
A.lAl.prototype={
$1(d){var x=this.a.a.c
x.cx.a0(0,this.b,d)
x.W()
return null},
$S:113}
A.lAk.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:90}
A.lAt.prototype={
$0(){return A.lAp(this.a)},
$S:9}
A.lAs.prototype={
$1(d){return new A.aTO(this.a.a.c,this.b)},
$S:z+23}
A.lAr.prototype={
$1(d){var x=null
return B.a([E.HN(!1,B.d(new D.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.lAq(this.b,d))],y.p)},
$S:200}
A.lAq.prototype={
$0(){var x=this.a.gbc()
x=x==null?null:x.a.c.ou(x.gc_())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lAD.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:u=v.a
t=u.c
t.toString
x=2
return B.ae(E.n_d(new A.lAC(u),t,y.y),$async$$0)
case 2:if(e===!0&&u.c!=null){u=u.a.c
u.f=!1
u.fe(H.bj)}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lAC.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a.a.c.b.b,s=B.d(new D.e(t).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),r=B.d(new D.e(t).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.ez0(B.a([E.jw(B.d(new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lAu(d)),E.jw(B.d(new D.e(t).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lAv(d))],y.p),r,s)},
$S:z+6}
A.lAu.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lAv.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.lAE.prototype={
$1(d){var x=this.a
new A.lAB(x,d).$0()
x.W()
return null},
$S:z+4}
A.lAB.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lAF.prototype={
$1(d){var x=this.a
new A.lAA(x,d).$0()
x.W()
return null},
$S:z+4}
A.lAA.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lAG.prototype={
$1(d){var x=this.a
new A.lAz(x,d).$0()
x.W()
return null},
$S:8}
A.lAz.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lAH.prototype={
$1(d){var x=this.a
new A.lAy(x,d).$0()
x.W()
return null},
$S:z+26}
A.lAy.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lAI.prototype={
$1(d){var x=this.a
new A.lAx(x,d).$0()
x.W()
return null},
$S:3}
A.lAx.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lAJ.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aX(C.i.a1(d*60))},
$S:z+27}
A.lAK.prototype={
$1(d){var x=this.a
new A.lAw(x,d).$0()
x.W()
return null},
$S:8}
A.lAw.prototype={
$0(){return this.a.e=C.i.a1(this.b*60)},
$S:0}
A.iO0.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc_(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qL(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nqC($.dn(),p.v(0,"start"),m,u,o,l,q.gpC(),n)
l=p.v(0,"end")
l=E.n6T(new A.cjN(r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iNL(t),u),l,u,u)
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.P)
for(x=y.E,w=0;w<3;++w){v=H.bh[w]
m.push(new E.qm(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}s=E.aXV(m,o,new A.iNM(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,l,s,E.a24(u,!1,u,!0,u,p.v(0,"note"),u,u,u,o,u,u,q,u,5,2,!1,new A.iNN(t),u,u,u,u,u)],y.p),C.k,u,C.b,C.j,12,C.c)},
$S:85}
A.iNL.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iNc(x,d).$0()
w.W()
return null},
$S:2}
A.iNc.prototype={
$0(){return this.a.gc_().c=this.b},
$S:0}
A.iNM.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iNb(x,d).$0()
w.W()
return null},
$S:1}
A.iNb.prototype={
$0(){return this.a.gc_().d=this.b},
$S:0}
A.iNN.prototype={
$1(d){var x=this.a,w=x.gc_()
new A.iNa(x,d).$0()
w.W()
return null},
$S:1}
A.iNa.prototype={
$0(){return this.a.gc_().e=this.b},
$S:0}
A.lNJ.prototype={
$0(){return new I.a5(new A.lMK(this.a),null)},
$S:z+5}
A.lMK.prototype={
$2(a7,a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=null,a6=B.S(a7,C.z)
a6=a6==null?a5:a6.gS()
a6=(a6==null?C.w:a6).Z(1)
x=$.dn()
w=B.U(B.an(x),B.av(x),B.aF(x)+(1-B.b5(x)),0,0,0,0)
x=this.a
v=new I.co(A.oCZ(x),x.w)
u=x.a.c
t=new I.co(new A.eoG(new D.e(u.b.b),u.gj7().length,x.a.c.jc(w),x.a.c.hq(w),a5),x.y)
s=x.a.c.gnN()
u=B.d(new D.e(x.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
r=y.p
q=B.a([],r)
if(s.length===0)q.push(E.HO(!1,a5,a5,a5,!1,a5,a5,a5,B.d(new D.e(x.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),a5))
for(p=s.length,o=0;n=s.length,o<n;s.length===p||(0,B.H)(s),++o)q.push(A.oCl(x,s[o]))
p=x.a.c.b.b
m=B.d(new D.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
p=n===0?a5:new D.e(p).nY(new B.aV(s,new A.lMn(),B.aM(s).l("aV<1>")).gaf(0),s.length)
p=p==null?a5:B.d(p,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q.push(E.HO(!1,Az.ah3,AA.TH,new A.lMo(x),!1,a5,G.eu3,p,m,a5))
l=new I.co(E.WN(q,u,Ay.ik,a5),x.x)
u=x.a.c.b.b
q=new D.e(u).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=new D.e(u).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst.")
m=B.a([],y.f)
for(p=x.a.c.gnZ(),n=p.length,o=0;o<p.length;p.length===n||(0,B.H)(p),++o){k=p[o]
j=x.a.c
i=j.b.b
h=k.a
m.push(new E.K8(new B.N(D.aW(h[3],i),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(j.c4(h[4]),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(new D.e(x.a.c.b.b).nM(k),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)))}g=A.nQG(x,"blocks",q,u,m)
u=B.d(new D.e(x.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q=B.a([],r)
for(p=x.a.c.gmJ(),n=p.length,m=y.w,j=y.O,o=0;o<p.length;p.length===n||(0,B.H)(p),++o){f=p[o]
i=D.aW(f.b,x.a.c.b.b)
h=B.a2(a7,C.z,m)
h=h==null?a5:h.w
h=h==null?a5:h.gS()
h=(h==null?C.w:h).Z(1)
e=x.a
d=f.d
if(h>=1.6){h=e.c.c4(d)
e=x.a.c.b.b
d=e===H.ao?"\u060c ":" \xb7 "
e=h+d+new D.e(e).gcr()[B.b5(f.f)-1]
h=e}else h=e.c.c4(d)
e=B.a2(a7,C.z,m)
e=e==null?a5:e.w
e=e==null?a5:e.gS()
e=(e==null?C.w:e).Z(1)>=1.6?a5:new B.N(new D.e(x.a.c.b.b).gcr()[B.b5(f.f)-1],a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q.push(new E.abn(new B.N(i,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(h,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.c4(AC.q9,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,new I.ax("today-later-lead-"+f.a,j)),e,new A.lMp(x,f),!1,a5,!1,a5,a5))}if(x.a.c.gmJ().length===0)q.push(E.HO(!1,a5,a5,a5,!1,a5,a5,a5,B.d(new D.e(x.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),a5))
a0=E.WN(q,u,a5,a5)
u=B.d(new D.e(x.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q=B.a([],r)
for(p=y.F,o=0;o<5;++o){a1=H.bS[o]
n=x.a.c
a2=D.aW(a1.b,n.b.b)
m=a1.a
f=n.jk(m)
m=Aj.i8(new E.WJ(a2,32,a5,new I.ax("today-team-lead-"+m,j)),1.15,0)
n=x.c.q(p)
n=n==null?a5:n.w.c
if(n==null)n=$.c2()
i=x.a
if(f==null)i=new D.e(i.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
else{i=i.c.b.b
i=D.aW(f.b,i)}h=x.c.q(p)
h=h==null?a5:h.w.c
if(h==null)h=$.c2()
q.push(new B.n(G.cnH,new F.b8(C.y,C.b,C.j,C.h,a5,C.c,a5,8,B.a([new B.a6(!0,m,a5),new F.bn(1,C.a8,B.h(B.a([new B.N(a2,a5,n.b.f,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(i,a5,h.b.e,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)],r),C.v,a5,C.b,C.j,2,C.c),a5)],r),a5),a5))}a3=E.WN(q,u,a5,a5)
u=x.a.c.jw(H.iQ)
a4=O.lm(new A.lMq(x),x.a.c.a.e.$0(),u,y.k)
u=new A.lMU()
q=x.a.c.b.b
p=$.dn()
n=new D.e(q).gcr()[B.b5(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new D.e(q).hI(p)
q=x.c
q.toString
q=E.c5(q)
if(q==null)q=$.c2()
q=B.d(n+m+p,a5,a5,a5,a5,a5,a5,a5,a5,a5,q.b.r,a5,a5,a5,a5,a5)
p=new D.e(x.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
x=x.c
x.toString
x=E.c5(x)
x=B.a([B.h(B.a([q,B.J(a5,a5,a5,B.d(p,a5,a5,a5,a5,a5,a5,a5,a5,a5,(x==null?$.c2():x).b.b,a5,a5,a5,a5,a5),!1,a5,a5,a5,a5,a5,!1,a5,!1,a5,a5,!0,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,C.o,a5)],r),C.v,a5,C.b,C.j,4,C.c)],r)
a6=a8.b/a6>=610
if(a6)x.push(E.FK(R.lT(a5,B.a([new R.fu(a5,a5,B.a([new A5.aOP(S.m5,v,a5),A1.iF,t],r))],y.S),G.e1R,S.dC,S.a0p),!1,L.iL,a5,a5,a5))
else C.d.D(x,B.a([E.FK(v,!1,L.iL,a5,a5,a5),E.FK(t,!1,a5,a5,a5,a5)],r))
if(a6)x.push(F.C(B.a([F.R(u.$1(B.a([l,g,a0],r)),6),F.R(u.$1(B.a([a3,a4],r)),5)],r),C.v,a5,C.b,C.j,20,a5,a5))
else C.d.D(x,B.a([l,g,a3,a4,a0],r))
return u.$1(x)},
$S:10}
A.lMn.prototype={
$1(d){return d.y},
$S:z+1}
A.lMo.prototype={
$0(){return this.a.bv(H.d7)},
$S:0}
A.lMp.prototype={
$0(){return this.a.dt(this.b)},
$S:0}
A.lMq.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=o.a.c.b.b,m=new D.e(n).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten")
n=new D.e(n).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t.")
x=B.a([],y.f)
for(w=J.P(o.a.c.z.a[0]),v=e.b;w.B();){u=w.gF()
t=o.a.c
s=t.b.b
r=u.a
t=new D.e(s).l5(u,t.cW(r[3]))
s=o.a.c.b.b
q=D.aW(r[4],s)
r=r[0]
v.toString
x.push(new E.K8(new B.N(t,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.N(q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.N(new D.e(s).oS(r,v),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)))}return A.nQG(o,"feed",m,n,x)},
$S:76}
A.lMU.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,16,C.c)},
$S:60}
A.lHR.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lHT.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t,s,r,q,p,o
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:p=v.a
o=p.c
o.toString
u=p.a
if(v.b){t=u.c
s=new D.e(t.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln")
r=s
s=t
t=r}else{t=u.c
s=new D.e(t.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten")
r=s
s=t
t=r}u.toString
x=2
return B.ae(A.maK(null,new A.lHV(p,v.c),new D.e(s.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,t,y.N),$async$$0)
case 2:q=e
if(p.c!=null&&q!=null){p=p.a.c
o=p.a
o.o_(q)
p.z=o.giV()
p.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lHV.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
p=new D.e(p).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
x=B.a([],y.c)
for(w=this.b,v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s=q.a.c
x.push(new P.bV(D.aW(t.b,s.b.b),r,r,new A.lHU(d,t),s.c4(t.d),C.ap,r,!0,r))}return new A.aXJ(x,o,p,r)},
$S:z+28}
A.lHU.prototype={
$0(){B.aB(this.a,!1).aQ(this.b.a)
return null},
$S:0}
A.lHW.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dW(s.a)
x=new D.e(t).ob(s)
u=new D.e(u.a.c.b.b).oK(x)
return W.cJ(C.F,B.J(v,v,v,B.d(x,L.jh,v,v,v,v,v,v,v,v,w.c.a.v6(w.d.k2,Aa.a5,44,1.05),v,C.U,v,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),V.aB)},
$S:95}
A.lHS.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:76}
A.lEU.prototype={
$0(){var x=this.b
return this.a.a.c.iP(B.a([x.a],y.s),!x.y)},
$S:0}
A.lET.prototype={
$3(d,e,f){var x,w,v,u=this,t=null,s=u.a,r=s.y,q=r||e.k(0,C.B),p=e.k(0,C.t),o=u.b,n=u.c,m=n.c
if(q){m.toString
m=E.c5(m)
x=E.FL(o,!1,(m==null?$.c2():m).at.a.b)}else{m.toString
m=E.c5(m)
x=E.qn(o,!1,(m==null?$.c2():m).at.a.b)}m=x.rY(p?o.fx:t)
if(r)o=B.b6(A_.cW,t,t,o.Q,t,t,t,t,t,t,t,16,t,t)
else o=new E.pD(p||e.k(0,C.T),7,t,t)
o=B.b9(B.Q(o,t,t),24,t)
w=D.aW(s.b,n.a.c.b.b)
v=n.c
v.toString
v=E.c5(v)
if(v==null)v=$.c2()
r=r?C.ki:C.aL
r=B.d(w,t,t,t,t,t,t,t,t,t,v.b.d.cuZ(r,C.a9),t,t,t,t,t)
v=n.a.c.c4(s.d)
n=n.c
n.toString
n=E.c5(n)
w=y.p
w=B.a([new E.jn(m,o,new I.ax("today-plan-lead-"+s.a,y.O)),F.R(B.h(B.a([r,B.d(v,t,t,t,t,t,t,t,t,t,(n==null?$.c2():n).b.e,t,t,t,t,t)],w),C.v,t,C.b,C.j,2,C.c),1)],w)
if(u.d)w.push(new E.pD(!0,9,t,At.kQ))
return new B.n(As.uT,F.C(w,C.h,t,C.b,C.j,12,t,t),t)},
$S:350}
A.lFY.prototype={
$2(d,e){var x,w,v,u,t,s=this,r=B.S(d,C.z)
r=r==null?null:r.gS()
r=(r==null?C.w:r).Z(230)
x=s.c
w=new A.lFZ(s.a,s.b,d,d.q(y.I).w===C.D,e.b<r,x,s.d)
r=B.a([],y.p)
for(x=I.a_(x,0,y.L),v=J.P(x.a),x=x.b,u=new I.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Z())
r.push(w.$2(t.a,t.b))}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:10}
A.lFZ.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=e.a,n=F.bo(o,q,q,q,q,p.d,q,q,q),m=r.b,l=m==="blocks"?C.U:r.c.q(y.I).w,k=e.c
l=B.jJ(k,l)
p=p.e
x=r.e
w=F.bo(l,q,q,q,!1,p,r.d!==x?C.nb:C.mw,q,q)
l=e.b
v=y.aX
v=B.v3(new B.iP(B.a([k,o,l],y.bU),v),new A.lG_(),v.l("b7.E"),y.aD).aC(0,", ")
o=y.p
k=B.a([],o)
u=r.f
if(d<u.length-1){t=r.r.c
t.toString
t=E.c5(t)
k.push(new B.dm(11,11,q,0,2,q,new B.aA((t==null?$.c2():t).a.ay,!0,q,q),q))}u=d===u.length-1?0:24
t=r.r
s=t.c
s.toString
s=E.c5(s)
if(s==null)s=$.c2()
t=t.c
t.toString
t=E.c5(t)
m=B.Q(B.b1(C.K,G.b8m,C.C,q,q,new B.ai(s.a.d,q,A2.e3((t==null?$.c2():t).a.ay,-1,C.O,1.5),q,q,q,q,C.bD),q,22,new I.ax("today-"+m+"-lead-"+d,y.O),q,q,q,q,22),q,q)
t=B.a([],o)
if(x)C.d.D(t,B.a([n,w],o))
else t.push(F.C(B.a([F.R(n,1),w],o),C.di,q,C.b,C.j,8,C.aN,q))
l.toString
t.push(F.bo(l,q,q,q,q,p,q,q,q))
k.push(new B.n(new B.K(0,0,0,u),F.C(B.a([new B.u(24,q,m,q),F.R(B.h(t,C.v,q,C.b,C.j,0,C.c),1)],o),C.v,q,C.b,C.j,12,q,q),q))
return B.J(q,q,q,new B.ac(C.N,q,C.a0,C.m,k,q),!0,q,q,q,q,q,!0,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,v,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q)},
$S:z+29}
A.lG_.prototype={
$1(d){return d.c},
$S:1206}
A.lUT.prototype={
$2(d,e){return new B.bv(new A.lUR(this.a,e),null,$.hz.h2$,null)},
$S:287}
A.lUR.prototype={
$2(d,e){return this.a.cir(d,this.b)},
$S:12}
A.lUM.prototype={
$1(d){return A.evF(this.a,d,this.b,this.c).b},
$S:31}
A.lUN.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.lUO.prototype={
$1(d){return Math.ceil(A.evF(this.a,d,this.b,1/0).a)},
$S:31}
A.lUP.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.lUQ.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.a,u=x.b
return new E.kh(E.qR(v,v.k1,10),new B.n(new B.K(u,10,u,10),B.h(B.a([new B.a6(!0,new B.u(w,x.c,B.d(e,w,w,w,w,w,w,w,w,w,x.d,w,w,w,w,w),w),w),W.cJ(C.F,new B.u(x.e,w,B.d(f,w,w,w,w,w,w,e+", "+f,w,w,x.f,w,w,w,w,w),w),V.aB)],y.p),C.v,w,C.b,C.j,5,C.c),w),new I.ax("today-stat-"+d,y.O))},
$S:553}
A.iwD.prototype={
$2(d,e){var x=e.d
x=!(x<1/0)||x>=100?4:2
return this.a.cip(d,x)},
$S:10}
A.iwu.prototype={
$1(d){var x=$.dn()
return B.an(d)===B.an(x)&&B.av(d)===B.av(x)&&B.aF(d)===B.aF(x)},
$S:147}
A.iwv.prototype={
$1(d){return A.evF(this.a,d,this.b,1/0).a},
$S:31}
A.iww.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.iwx.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.iwC.prototype={
$1(d){return this.a.c.aX(C.i.a1(d*60))},
$S:4}
A.iwy.prototype={
$1(d){return A.evF(this.a,this.b.$1(d.a),this.c,1/0).a},
$S:z+30}
A.iwz.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.iwB.prototype={
$1(d){var x=this.b[C.i.a1(d)]
return this.a.c.gcr()[B.b5(x)-1]},
$S:4}
A.iwA.prototype={
$2(d3,d4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6=this,c7=null,c8=d4.b,c9=y.c0.a(d4.e),d0=Math.abs(c9.gka()),d1=d4.y,d2=d1==null?c7:d1.b
d1=d3.q(y.I).w
x=d4.as.k(0,C.t)
w=d2!=null
v=w&&c9.dO(0,d2)>c8.gb4().a!==(d1===C.D)
d1=c6.b
u=d1.k1
t=E.qR(d1,u,10)
s=c6.c===0
r=y.o
if(s){r=B.a([],r)
for(q=d4.w,p=q.length,o=c8.d,n=0;n<q.length;q.length===p||(0,B.H)(q),++n){m=q[n]
if(m.a===0)r.push(new B.v(m,o))}l=r}else{r=B.a([],r)
for(q=d4.w,p=q.length,n=0;n<q.length;q.length===p||(0,B.H)(q),++n){m=q[n]
r.push(new B.v(m,m.b))}l=A.oOR(r,c6.d*1.6,y.ck)}r=x?t.rY(d1.fx):t
q=y.p
p=B.a([],q)
if(s){s=c8.a
o=c8.b
p.push(B.dI(c7,B.Q(B.d(c6.a.c.j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),c7,c7,c7,c7,c7,c7,c7,c7,c7,c6.e,C.a1,c7,c7,c7,c7),c7,c7),c8.d-o,c7,s,c7,o,c8.c-s))}for(s=l.length,o=c8.a,k=c8.c-o,j=c6.f,i=12+c6.r,h=i-10,g=c6.d/2,f=c6.e,n=0;n<l.length;l.length===s||(0,B.H)(l),++n){e=l[n]
d=e.b
C.d.D(p,B.a([new B.lQ(o,d-0.5,c7,c7,k,1,new B.aA(j.C(0.14),!0,c7,c7),c7),new B.dm(4,d-g,c7,c7,h,c7,new W.iG(V.aB,C.aK,new B.N(e.a.c,c7,f,c7,c7,c7,c7,!1,c7,c7,c7,c7,c7,c7,c7,c7,c7),c7),c7)],q))}for(s=I.a_(C.d.gcL(d4.x).b,0,y.cJ),o=J.P(s.a),s=s.b,k=new I.a0(o,s),h=y.O,g=c6.a,e=g.c,a0=c6.Q,a1=c6.y+8<=d0,a2=d0/2,a3=c8.d,a4=d4.f,a5=c8.b,a6=a3-a5,g=g.d,a7=d0*0.34,a8=d0*0.68,a9=d4.a.b-a3,b0=c6.w,b1=c6.x,b2=c6.z,b3=e.a===H.ao;k.B();){b4=k.c
b4=b4>=0?new B.v(s+b4,o.gF()):B.M(B.Z())
b5=b4.a
b6=b4.b
b4=b6.a
b7=c9.dO(0,b4)
b8=j.C(u.cN()>0.4?0.09:0.1)
b9=new B.aj(2,2)
c0=c9.dO(0,b4)
if(g[b5]===0)c1=2
else{c1=b6.b
c1.toString
c1=C.i.G(a3-a4.dO(0,c1),1,a6)}c2=""+b5
c3=d2===b5||b5===b0?b1:j
c4=new B.aj(2,2)
b4=c9.dO(0,b4)
if(a1)c5=b2[b5]
else{c5=a0[b5]
c5=(b3?H.cd[B.b5(c5)-1]:e.gcr()[B.b5(c5)-1])[0]}C.d.D(p,B.a([new B.lQ(b7-a7,a5,c7,c7,a8,a6,new B.ad(new B.ai(b8,c7,c7,new B.dK(b9,b9,b9,b9),c7,c7,c7,C.V),C.S,c7,c7),c7),new B.lQ(c0-a7,c7,c7,a9,a8,c1,new B.ad(new B.ai(c3,c7,c7,new B.dK(c4,c4,c4,c4),c7,c7,c7,C.V),C.S,c7,new I.ax("today-day-slot-"+c2,h)),c7),new B.lQ(b4-a2,c7,c7,6,d0,c7,new B.d6(C.K,c7,c7,new B.N(c5,c7,f,c7,c7,c7,c7,c7,c7,c7,1,c7,c7,c7,c7,c7,new I.ax("today-day-label-"+c2,h)),c7),c7)],q))}if(w){c9=v?i:c7
w=v?c7:12
d1=A2.e3(d1.ay,-1,C.O,1)
s=B.b3(3)
a0=a0[d2]
a0=e.gcr()[B.b5(a0)-1]
q=b3?"\u060c ":" \xb7 "
p.push(new B.dm(c9,5,w,c7,c7,c7,new B.ad(new B.ai(u,c7,d1,s,c7,c7,c7,C.V),C.S,new B.n(Av.Kv,B.d(a0+q+e.aX(g[d2]),c7,c7,c7,c7,c7,c7,c7,c7,c7,c6.as.b.e.u(j),c7,c7,c7,c7,c7),c7),c7),c7))}return new E.kh(r,new B.ac(C.N,c7,C.a0,C.m,p,c7),L.iM)},
$S:z+31}
A.m_u.prototype={
$1(d){return new E.a27(d,null)},
$S:z+33}
A.m_c.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.ez0(B.a([E.eyn(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.lZV(d)),E.jw(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lZW(d)),E.HN(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.lZX(d))],y.p),u,v)},
$S:z+6}
A.lZV.prototype={
$0(){B.aB(this.a,!1).aQ(null)
return null},
$S:0}
A.lZW.prototype={
$0(){B.aB(this.a,!1).aQ(!1)
return null},
$S:0}
A.lZX.prototype={
$0(){B.aB(this.a,!1).aQ(!0)
return null},
$S:0}
A.m0a.prototype={
$0(){return this.a.bv(this.b)},
$S:0}
A.lYO.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.a.c
if(!o.f){o=o.b.b
x=B.d(new D.e(o).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
return A.aXT(E.btZ(E.HN(!1,B.d(new D.e(o).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,q,new A.lYz(p)),q,x),q,!0,q)}switch(o.r.a){case 0:o=A.oDI(p)
break
case 1:o=A.ouF(p)
break
case 2:o=A.oBp(p)
break
case 3:o=A.oBo(p)
break
default:o=q}x=B.a([],y.cV)
for(w=I.a_(B.a([new B.v(p.w,K.aG),new B.v(p.x,K.bp),new B.v(p.y,K.bp),new B.v(p.z,K.aG)],y.U),0,y.b),v=J.P(w.a),w=w.b,u=new I.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Z())
s=t.a
r=t.b
t=p.a.c.b.b
x.push(new E.a28(r.a,new D.e(t).gkh()[s].a,new D.e(t).gkh()[s].b,r.b))}w=p.a.c
v=w.CW
return E.nqV(p.cis(o),w.gpF(),v,x)},
$S:135}
A.lYz.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fe(H.bj)
return null},
$S:0}
A.lXl.prototype={
$1(d){return this.a.bv(H.bJ[d])},
$S:2}
A.lXj.prototype={
$3(d,e,f){var x,w,v,u,t,s=null,r=f.b,q=r===K.bM,p=f.a,o=p.k(0,C.Y),n=o||p.k(0,C.B),m=this.a,l=m.c
l.toString
l=E.c5(l)
x=(l==null?$.c2():l).a
l=n?E.FL(x,!1,10):E.qn(x,!1,10)
w=l.rY(p.k(0,C.t)?x.fx:s)
l=x.Q
v=B.mY(e.b,new B.bb(17,s,s,s,s,l,s,s,s),s)
u=new E.pD(o,6,s,s)
p=q?C.W:C.a1
m=m.c
if(q){m.toString
m=E.c5(m)
m=(m==null?$.c2():m).b.d}else{m.toString
m=E.c5(m)
m=(m==null?$.c2():m).b.e}t=B.d(e.a,s,s,s,s,s,s,s,s,s,m.u(l),p,s,s,s,s)
p=q?10:7
m=q?12:3
l=y.p
if(q)r=F.C(B.a([u,v,F.R(t,1)],l),C.h,s,C.b,C.j,9,s,s)
else{l=B.a([F.C(B.a([v,u],l),C.h,s,C.bL,C.j,5,s,s)],l)
if(r===K.bl)l.push(t)
r=B.h(l,C.h,s,C.b,C.f,3,C.c)}return new B.n(B0.dj,new E.kh(w,new B.n(new B.K(m,p,m,p),r,s),s),s)},
$S:z+34}
A.lXk.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p="Fieldwork Studio",o=e.a
if(o===K.bl){o=B.S(d,C.z)
x=o==null?q:o.gS()
if(x==null)x=C.w
w=new A.lXm(this.a,x,d)
o=B.a([],y.p)
for(v=e.b,u=0;u<4;++u){t=H.bJ[u]
o.push(new F.bn(w.$1(t),C.a8,v[t.a],q))}return new E.E4(q,q,I.eq(!0,new B.n(B1.z0,F.C(o,C.h,q,C.b,C.j,0,q,q),q),!0,!1,C.H,!0,!1),q)}s=o===K.bM
o=s?240:72
if(s){v=this.a
r=v.c
r.toString
r=E.c5(r)
r=(r==null?$.c2():r).d.d
if(r==null)r=0.7
v=v.c
v.toString
v=E.c5(v)
v=F.C(B.a([Z.aii,new F.au(1,C.R,new AM.bD(r,B.d("Stint",q,q,q,q,q,q,q,q,q,(v==null?$.c2():v).b.c.cl(C.ag),q,q,q,q,q),q),q)],y.p),C.h,q,C.b,C.j,9,q,q)}else v=B4.a9N
v=B.a([new B.u(q,56,new B.n(B3.jo,v,q),q)],y.p)
if(s)v.push(new E.a23(B.d(new D.e(this.a.a.c.b.b).j(p,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,q,q))
C.d.D(v,e.b)
return new B.u(o,q,new E.E4(q,q,I.eq(!0,new B.n(B2.a7h,B.h(v,C.k,q,C.b,C.j,0,C.c),q),!0,!1,C.H,!0,!0),q),q)},
$S:z+35}
A.lXm.prototype={
$1(d){var x,w,v=null,u=this.b
if(u.Z(1)<=1.4)return 1
x=this.a
w=new D.e(x.a.c.b.b).O0(d)
x=x.c
x.toString
x=E.c5(x)
return C.i.cc(AW.ks(v,B.bd(v,v,v,v,v,v,v,v,v,(x==null?$.c2():x).b.e,w),this.c.q(y.I).w,u)+14)},
$S:z+36}
A.hIo.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfz().b,u=new A.hIq(w),t=new A.hIA(v),s=t.$1(C.ae),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.ae
break
case 2:q=C.I
break}return E.nqw(q,new A.hI3(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.hI4(u),new A.hI5(u),L.i9,s,"Stint")},
$S:z+37}
A.hIq.prototype={
$0(){var x=this.a
return new A.cm1(x.gfz(),x.e)},
$S:43}
A.hIA.prototype={
$1(d){var x=this.a,w=E.o4N(x.r,x.f,d)
if(x.c)return w.lD(B6.hZ)
return w},
$S:z+38}
A.hI4.prototype={
$1(d){return B.a([A.nkd(new A.hHL(this.a))],y.ci)},
$S:152}
A.hHL.prototype={
$1(d){return this.a.$0()},
$S:7}
A.hI5.prototype={
$1(d){return A.nkd(new A.hHK(this.a))},
$S:106}
A.hHK.prototype={
$1(d){return this.a.$0()},
$S:7}
A.hI3.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.b,o=B.a2(d,q,y.w).w,n=p.d
if(n==null){n=B.S(d,C.z)
n=n==null?q:n.gS()
if(n==null)n=C.w}else n=new B.c0(n)
n=o.oF(!0,n)
o=y.C
x=y.aI
w=B.az(o,x)
for(v=[!1,!0],u=this.a,t=0;t<2;++t){s=v[t]
r=!s
w.D(0,B.bT([new B.cG(C.f8,r,!1,!1,s,C.aO),new A.hHM(u),new B.cG(C.cT,r,!1,!1,s,C.aO),new A.hHN(u)],o,x))}return new O.ho(p,B.hy(new Ao.hx(w,e,q),n),q)},
$S:z+25}
A.hHM.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.i5()},
$S:0}
A.hHN.prototype={
$0(){var x=this.a.e.gbc()
return x==null?null:x.UT()},
$S:0}
A.mc2.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:127};(function aliases(){var x=A.cqi.prototype
x.bxS=x.m})();(function installTearOffs(){var x=a._instance_0u
x(A.c_F.prototype,"giv","cd",3)
var w
x(w=A.brq.prototype,"gUS","UT",2)
x(w,"gip","ec",3)
x(w,"gkT","i5",2)})();(function inheritance(){var x=a.mixinHard,w=a.inheritMany,v=a.inherit
w(B.i,[A.aXJ,A.cjN,A.dtJ,A.eoG,A.dr3])
w(B.d7,[A.eyF,A.eyB,A.eyE,A.iF0,A.iF1,A.iHH,A.iHI,A.iHJ,A.iHK,A.iHL,A.iHM,A.iHN,A.iHO,A.iHQ,A.iHR,A.lzI,A.kfi,A.kfA,A.jff,A.jfe,A.jfd,A.jeQ,A.jeP,A.jeN,A.jeO,A.jeB,A.jeA,A.jez,A.jey,A.jex,A.jeT,A.jes,A.jet,A.jeJ,A.jeS,A.jf9,A.jf_,A.jf0,A.jf1,A.jf2,A.jf8,A.jf4,A.mbH,A.mbI,A.mb9,A.lAn,A.lAm,A.lAl,A.lAk,A.lAs,A.lAr,A.lAC,A.lAE,A.lAF,A.lAG,A.lAH,A.lAI,A.lAK,A.iNL,A.iNM,A.iNN,A.lMn,A.lMU,A.lHR,A.lHV,A.lHW,A.lET,A.lG_,A.lUM,A.lUO,A.lUQ,A.iwu,A.iwv,A.iwC,A.iwy,A.iwB,A.m_u,A.m_c,A.lXl,A.lXj,A.lXm,A.hIA,A.hI4,A.hHL,A.hI5,A.hHK,A.mc2])
w(B.dV,[A.eyC,A.eyA,A.eyD,A.iEr,A.iEs,A.iJY,A.iJB,A.iHS,A.jfc,A.jeR,A.jeM,A.jeL,A.jeH,A.jf5,A.jf3,A.m3y,A.lAL,A.lAJ,A.iO0,A.lMK,A.lMq,A.lHS,A.lFY,A.lFZ,A.lUT,A.lUR,A.lUN,A.lUP,A.iwD,A.iww,A.iwx,A.iwz,A.iwA,A.lYO,A.lXk,A.hIo,A.hI3])
w(B.k,[A.ciS,A.aTO,A.cjQ,A.bR_,A.cm1])
w(B.m,[A.c_F,A.c07,A.cqi,A.brq,A.d8w])
w(B.dR,[A.jeC,A.jeD,A.jeE,A.jeF,A.jeG,A.jeU,A.jeu,A.jer,A.jev,A.jew,A.jeq,A.jep,A.jeI,A.jeK,A.jfa,A.jfb,A.jeZ,A.jeY,A.jeX,A.jeW,A.jf6,A.jf7,A.mba,A.lAM,A.lAo,A.lAt,A.lAq,A.lAD,A.lAu,A.lAv,A.lAB,A.lAA,A.lAz,A.lAy,A.lAx,A.lAw,A.iNc,A.iNb,A.iNa,A.lNJ,A.lMo,A.lMp,A.lHT,A.lHU,A.lEU,A.lZV,A.lZW,A.lZX,A.m0a,A.lYz,A.hIq,A.hHM,A.hHN])
v(A.ekF,A.cqi)
x(A.cqi,B.dt)})()
B.cy(b.typeUniverse,JSON.parse('{"aXJ":{"i":[],"b":[]},"ciS":{"k":[],"b":[]},"aTO":{"k":[],"b":[]},"c07":{"m":["aTO"]},"cjQ":{"k":[],"b":[]},"brq":{"m":["cm1"]},"bR_":{"k":[],"b":[]},"cm1":{"k":[],"b":[]},"c_F":{"m":["ciS"]},"cjN":{"i":[],"b":[]},"dtJ":{"i":[],"b":[]},"ekF":{"m":["cjQ"]},"eoG":{"i":[],"b":[]},"dr3":{"i":[],"b":[]},"d8w":{"m":["bR_"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eS"),q:x("qQ<eS>"),M:x("qQ<en>"),R:x("qQ<uB>"),i:x("qQ<xb>"),V:x("qQ<A>"),Y:x("qm<eS>"),x:x("qm<ef>"),E:x("qm<l>"),u:x("qm<ek>"),J:x("qm<el>"),G:x("qm<r>"),L:x("K8"),k:x("aX"),D:x("jg"),I:x("e2"),m:x("cj<x,pi>"),Q:x("o<MY>"),A:x("o<qQ<eS>>"),_:x("o<qQ<en>>"),B:x("o<qQ<uB>>"),W:x("o<qQ<xb>>"),a:x("o<qQ<A>>"),K:x("o<qm<eS>>"),r:x("o<qm<ef>>"),P:x("o<qm<l>>"),d:x("o<qm<ek>>"),j:x("o<qm<el>>"),ae:x("o<qm<r>>"),X:x("o<QJ>"),f:x("o<K8>"),cV:x("o<a28>"),bT:x("o<f>"),g:x("o<aX>"),e:x("o<cF>"),aa:x("o<de>"),c:x("o<bV>"),aJ:x("o<cV>"),T:x("o<dU>"),U:x("o<+(dN<m<k>>,jv)>"),o:x("o<+(eW,r)>"),a8:x("o<+glyph,name,run(j,l,~())>"),ci:x("o<d5<@>>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),n:x("o<r>"),bU:x("o<b?>"),bs:x("al<fk>"),z:x("al<m<k>>"),dc:x("al<c07>"),t:x("al<brq>"),cd:x("b2<aX,l>"),Z:x("b2<l,r>"),w:x("eT"),aw:x("en"),c0:x("ES"),cJ:x("cF"),ck:x("eW"),b:x("+(dN<m<k>>,jv)"),aL:x("+glyph,name,run(j,l,~())"),C:x("h_"),aV:x("ef"),N:x("l"),cL:x("ek"),b3:x("el"),aC:x("uB"),aG:x("xb"),v:x("lE<l>"),O:x("ax<l>"),aX:x("iP<N>"),l:x("b"),F:x("aUk"),y:x("A"),cb:x("r"),bL:x("x"),cM:x("a8?"),aD:x("l?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
G.b8m=new E.pD(!1,10,null,null)
G.b8O=new E.abv(null,24,null)
G.cnH=new B.K(12,11,12,11)
G.dCc=new B.c4(Ab.k2,17,null,null,null,null,null,null,null,null,null,null,null,null)
G.dCq=new B.c4(A7.FS,16,null,null,null,null,null,null,null,null,null,null,null,null)
G.dDi=new B.c4(Ar.pi,14,null,null,null,null,null,null,null,null,null,null,null,null)
G.dOM=x([AY.a9J,AZ.v2,B_.r7,A7.FS],B.L("o<j>"))
G.cwn=new R.RZ(6)
G.cwm=new R.RZ(5)
G.e1R=new B.cj([0,G.cwn,1,AD.azJ,2,G.cwm],y.m)
G.cwk=new Aw.wD(10)
G.e3X=new B.cj([1,G.cwk],y.m)
G.fjz=new B.aJ(AB.th,B.L("aJ<h3?>"))
G.eU3=new B.E(48,64)
G.fjf=new B.aJ(G.eU3,B.L("aJ<E?>"))
G.eu3=new A8.bf(null,null,null,null,null,null,null,null,null,G.fjz,G.fjf,null,null,null,null,null,null,null,null,null,null,null,null,A9.aS)
G.eus=new A8.bf(null,null,null,null,null,null,null,null,null,AT.b4n,null,null,null,null,null,null,null,null,null,null,null,null,null,A9.aS)
G.fch=new AN.aQ3(68,48,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pei","oac",()=>{var w,v,u,t,s=B.a([],B.L("o<oM>"))
for(w=$.nq7(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.w9(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["SLRM5laAlSGMxmskVHv/VQtkSlk="]=a.current})($__dart_deferred_initializers__);