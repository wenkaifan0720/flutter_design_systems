((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={aXY:function aXY(d,e,f,g){var _=this
_.c=d
_.e=e
_.f=f
_.a=g},ezw:function ezw(){},ezt:function ezt(d){this.a=d},ezr:function ezr(d,e){this.a=d
this.b=e},ezu:function ezu(d,e){this.a=d
this.b=e},ezs:function ezs(d,e,f){this.a=d
this.b=e
this.c=f},ezv:function ezv(d){this.a=d},
nPt(d){var x,w,v,u,t,s=null,r=Q.wf(d.a.c).a,q=r[3],p=r[1],o=r[0],n=r[2]
r=d.a.c.b.b
x=new D.e(r).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
r=new D.e(r).aY(q)
w=new D.e(d.a.c.b.b).mK(q)
v=p===0
u=v?s:new D.e(d.a.c.b.b).aY(Math.abs(p))
A:{if(0===p){t=s
break A}if(p>0){t=K.dS
break A}t=K.eS
break A}r=A.n88(u,v?s:new D.e(d.a.c.b.b).j("vs the week before","\u0645\u0642\u0627\u0631\u0646\u0629 \u0628\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031\u3068\u306e\u6bd4\u8f03","gg\xfc. der Vorwoche"),s,x,t,r,w)
x=d.a.c.b.b
w=new D.e(x).j("Average day","\u0645\u062a\u0648\u0633\u0637 \u0627\u0644\u064a\u0648\u0645","1\u65e5\u306e\u5e73\u5747","Tagesschnitt")
x=new D.e(x).aY(o)
u=new D.e(d.a.c.b.b).mK(o)
return B.a([r,A.n88(s,s,new D.e(d.a.c.b.b).q0(n),w,s,x,u)],y.X)},
oy_(d){var x,w,v,u=null,t=d.a.c.glk().length
A:{if(0===t){x=u
break A}x=d.a.c
w=x.b.b
v=new D.e(w).j("Within estimate","\u0636\u0645\u0646 \u0627\u0644\u062a\u0642\u062f\u064a\u0631","\u898b\u7a4d\u3082\u308a\u5185","Innerhalb der Sch\xe4tzung")
x=new D.e(w).pk(x.gpB(),t)
x=A.n88(u,u,new D.e(d.a.c.b.b).j("finished tasks","\u0645\u0646 \u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af","erledigte Aufgaben"),v,u,x,u)
break A}return x},
nOB(d,e,f){var x=null
return E.FQ(B.h(B.a([new E.a2h(new B.aI(new A.kgo(e),x),x,G.ev1,x),f],y.p),C.k,x,C.b,C.j,8,C.c),!1,x,x,x,x)},
nP7(d){var x="When you worked",w="\u0623\u0648\u0642\u0627\u062a \u0639\u0645\u0644\u0643",v="Wann du gearbeitet hast",u=Q.wd(d.a.c),t=d.a.c,s=t.b.b
return A.nOB(d,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),new E.bui(u.c,u.a,u.b,new D.e(s).j(x,w,"\u4f5c\u696d\u3057\u305f\u6642\u9593\u5e2f",v),0,60,new D.e(s).glb(),Q.we(t),null))},
nOP(d,e){var x,w=null,v="Estimate and actual time",u="\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0645\u0642\u062f\u0651\u0631 \u0648\u0627\u0644\u0641\u0639\u0644\u064a",t="\u898b\u7a4d\u3082\u308a\u3068\u5b9f\u969b\u306e\u6642\u9593",s="Gesch\xe4tzte und tats\xe4chliche Zeit",r=new D.e(d.a.c.b.b).j(v,u,t,s),q=y.p,p=B.a([],q),o=d.a.c.glk().length,n=d.a,m=d.c
if(o===0){q=new D.e(n.c.b.b).j("Finish a task you tracked time on to compare it here.","\u0623\u0643\u0645\u0644 \u0645\u0647\u0645\u0629 \u0633\u062c\u0651\u0644\u062a \u0648\u0642\u062a\u064b\u0627 \u0639\u0644\u064a\u0647\u0627 \u0644\u062a\u0642\u0627\u0631\u0646\u0647\u0627 \u0647\u0646\u0627.","\u6642\u9593\u3092\u8a08\u6e2c\u3057\u305f\u30bf\u30b9\u30af\u3092\u5b8c\u4e86\u3059\u308b\u3068\u3001\u3053\u3053\u3067\u6bd4\u8f03\u3067\u304d\u307e\u3059\u3002","Erledige eine Aufgabe mit erfasster Zeit, um sie hier zu vergleichen.")
m.toString
m=E.c5(m)
p.push(B.d(q,w,w,w,w,w,w,w,w,w,(m==null?$.c1():m).b.e,w,w,w,w,w))}else{o=new D.e(n.c.b.b).j("Each mark is a finished task: its estimate across, the time it took up.","\u0643\u0644 \u0639\u0644\u0627\u0645\u0629 \u0645\u0647\u0645\u0629 \u0645\u0643\u062a\u0645\u0644\u0629: \u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0623\u0641\u0642\u064a\u064b\u0627 \u0648\u0627\u0644\u0648\u0642\u062a \u0627\u0644\u0641\u0639\u0644\u064a \u0639\u0645\u0648\u062f\u064a\u064b\u0627.","\u5370\u306f\u5b8c\u4e86\u3057\u305f\u30bf\u30b9\u30af\u3067\u3059\u3002\u6a2a\u304c\u898b\u7a4d\u3082\u308a\u3001\u7e26\u304c\u5b9f\u969b\u306b\u304b\u304b\u3063\u305f\u6642\u9593\u3067\u3059\u3002","Jede Markierung ist eine erledigte Aufgabe: waagerecht die Sch\xe4tzung, senkrecht die tats\xe4chliche Zeit.")
m.toString
m=E.c5(m)
o=B.d(o,w,w,w,w,w,w,w,w,w,(m==null?$.c1():m).b.e,w,w,w,w,w)
n=d.a.c
m=new D.e(n.b.b).j(v,u,t,s)
n=Q.wb(n)
x=d.a.c
C.d.D(p,B.a([o,new E.buw(n,m,new A.kgG(d),new D.e(x.b.b).glb(),Q.wc(x),e,w)],q))}return A.nOB(d,r,B.h(p,C.k,w,C.b,C.j,12,C.c))},
ow4(d){var x=null
return AP.vH(B.J(x,x,x,B.tT(C.m,x,d.e,C.dZ,B.uL(),new A.jg6(d),x,x,C.j4,!1,x,C.jg),!1,x,x,x,x,x,!1,x,!0,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,C.o,x),new A.jg7(d),y.H)},
ow_(d,e){return new I.a5(new A.jfJ(d),null)},
ovY(a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i="Clear",h="\u0645\u0633\u062d",g="\u30af\u30ea\u30a2",f="Leeren",e=a2.a.c,d=e.c,a0=e.gjo(),a1=J.hf(a2.a.c.z.a[3])&&d.gng()
e=a2.a.c
x=e.gdV()
e=e.b.b
w=B.d(new D.e(e).j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
v=y.p
w=E.aXU(B.a([a2.Th(AK.qc,new D.e(e).j("Refresh","\u062a\u062d\u062f\u064a\u062b","\u66f4\u65b0","Aktualisieren"),x),a2.gx5()],v),j,w)
e=a2.a.c.b.b
u=new D.e(e).j("Title or ID","\u0627\u0644\u0639\u0646\u0648\u0627\u0646 \u0623\u0648 \u0627\u0644\u0631\u0642\u0645","\u30bf\u30a4\u30c8\u30eb\u307e\u305f\u306fID","Titel oder ID")
t=new D.e(e).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
t=E.nrZ(new D.e(e).j(i,h,g,f),a2.f,u,new A.jft(a2),t)
u=A.ow3(a2)
e=d.giZ()
s=a2.a
if(e===0)e=new D.e(s.c.b.b).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")
else{e=s.c.b.b
e=new D.e(e).j("Filters","\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f","Filter")+" ("+new D.e(e).dL(d.giZ())+")"}u=E.jw(B.d(e,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),G.dCZ,!1,j,u)
e=a2.a.c
s=e.e
e=e.b.b
e=B.a([t,F.bd(M.L,B.a([u,E.jw(B.d(s?new D.e(e).j("Cancel selection","\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u062a\u062d\u062f\u064a\u062f","\u9078\u629e\u3092\u3084\u3081\u308b","Auswahl abbrechen"):new D.e(e).j("Select tasks","\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u9078\u629e","Aufgaben ausw\xe4hlen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,!1,j,new A.jfu(a2))],v),M.av,C.w,M.L,4,8,j)],v)
if(d.giZ()>0){u=B.a([],v)
t=d.a
if(t!==L.fn)u.push(E.nrN(B.d(new D.e(a2.a.c.b.b).tq(t),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),new D.e(a2.a.c.b.b).j(i,h,g,f),new A.jfv(a2),j,!0))
for(t=d.d,t=t.gaN(t);t.B();){s=t.gF()
u.push(new E.abx(new B.N(a2.a.c.c7(s),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,new A.jfw(a2,s),new D.e(a2.a.c.b.b).j(i,h,g,f),j))}for(t=d.e,t=t.gaN(t);t.B();){s=t.gF()
u.push(new E.abx(new B.N(a2.a.c.cZ(s),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,new A.jfx(a2,s),new D.e(a2.a.c.b.b).j(i,h,g,f),j))}e.push(A6.hX(u,M.av,C.w,8,8))}u=a2.a.c
if(u.e){t=y.N
u=B.J(j,j,j,E.n8b(B.d(new D.e(u.b.b).or(T.fI(u.d,t).a.a),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),Z.a2r),!1,j,j,j,j,j,!1,j,!1,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,!0,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,C.o,j)
s=new D.e(a2.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
r=B.a([],v)
for(q=A.nNb(a2,T.fI(a2.a.c.d,t)),p=y.v,o=0;o<3;++o){n=q[o]
m=n.b
l=a2.a.c
k=B.mz(t)
k.D(0,l.d)
l=new T.lD(k,p).gag(0)===0?j:n.c
r.push(new E.buH(m,new E.a2f(new B.c4(n.a,17,j,j,j,j,j,j,j,j,j,j,j,j),m,l,j,j,j),j))}t=E.n8d(r,s)
s=a2.a.c
e.push(F.bd(M.L,B.a([u,t,E.jw(B.d(new D.e(s.b.b).j("Select all results","\u062a\u062d\u062f\u064a\u062f \u0643\u0644 \u0627\u0644\u0646\u062a\u0627\u0626\u062c","\u7d50\u679c\u3092\u3059\u3079\u3066\u9078\u629e","Alle Ergebnisse ausw\xe4hlen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j,!1,j,s.goq())],v),M.ax,C.w,M.L,8,8,j))}e.push(a2.jR(new A.jfy(a0,a1,a2)))
return E.nrY(A.aY7(B.h(e,C.k,j,C.b,C.j,12,C.c),j,!0,w),x)},
ow0(d,e){var x,w,v,u=null,t=e.a,s=y.N,r=B.cu([t],s),q=A.nNc(d,r),p=d.a.c,o=p.b.b,n=new D.e(o).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen"),m=e.b
o=B.d(D.aW(m,o),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
p=p.c7(e.d)
x=d.a.c.b.b
w=x===H.ao?"\u060c ":" \xb7 "
x=B.d(p+w+new D.e(x).hK(e.f),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
p=d.a.c
if(p.e)p=T.fI(p.d,s).a.k(0,t)
else{p=p.as
p=(p==null?u:p.b.a)===t}w=d.a.c
if(w.e){t=T.fI(w.d,s).a.k(0,t)
t=E.cti(new A.jfL(d,e),D.aW(m,d.a.c.b.b),!1,t)}else t=new E.WW(w.cZ(e.e),30,u,u)
v=new E.bu8(q,E.HU(!1,u,t,new A.jfM(d,e),p,!1,u,x,o,u),n,u)
if(d.a.c.e)return v
return F.D(B.a([F.R(v,1),new B.n(AJ.mj,A.ovZ(d,r),u)],y.p),C.h,u,C.b,C.j,0,u,u)},
ovZ(d,e){return E.nrT(new A.jfz(d,e),A.nNc(d,e),new D.e(d.a.c.b.b).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen"))},
nNc(d,e){var x,w,v,u,t,s,r=null,q=y.aJ,p=B.a([],q)
for(x=I.a_(A.nNb(d,e),0,y.aL),w=J.P(x.a),x=x.b,v=new I.a0(w,x);v.B();){u=v.c
u=u>=0?new B.v(x+u,w.gF()):B.M(B.Y())
t=u.b
s=B.a([],q)
if(u.a===2)s.push(AI.HN)
s.push(new AH.cW(t.b,r,r,t.c,r,r,r,r,!1,!1))
C.d.D(p,s)}return p},
nNb(d,e){var x,w,v,u=e.gf8(e)&&J.n8(d.a.c.z.a[3],new A.jfk(e)).cK(0,new A.jfl()),t=d.a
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
return B.a([new B.Mt(Ad.ju,x,new A.jfm(d,e,u)),new B.Mt(AF.FZ,new D.e(w).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben"),new A.jfn(d,e)),new B.Mt(AG.nk,new D.e(w).j("Delete","\u062d\u0630\u0641","\u524a\u9664","L\xf6schen"),new A.jfo(d,e))],y.a8)},
c4K(d,e,f){var x=0,w=B.ar(y.H),v,u,t
var $async$c4K=B.as(function(g,h){if(g===1)return B.ao(h,w)
for(;;)switch(x){case 0:u=d.a.c.as
t=e.k(0,u==null?null:u.b.a)
if(t){x=3
break}else h=t
x=4
break
case 3:x=5
return B.ae(d.cI(),$async$c4K)
case 5:h=!h
case 4:if(h){x=1
break}if(d.c!=null)f.$0()
case 1:return B.ap(v,w)}})
return B.aq($async$c4K,w)},
dFI(d,e){var x=0,w=B.ar(y.H),v,u,t,s
var $async$dFI=B.as(function(f,g){if(f===1)return B.ao(g,w)
for(;;)switch(x){case 0:s=d.c
s.toString
v=d.a.c.b.b
u=new D.e(v).j("Move to project","\u0646\u0642\u0644 \u0625\u0644\u0649 \u0645\u0634\u0631\u0648\u0639","\u5225\u306e\u30d7\u30ed\u30b8\u30a7\u30af\u30c8\u3078\u79fb\u52d5","In Projekt verschieben")
x=2
return B.ae(A.mbQ(null,new A.jfB(d),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),s,u,y.N),$async$dFI)
case 2:t=g
x=t!=null&&d.c!=null?3:4
break
case 3:x=5
return B.ae(A.c4K(d,e,new A.jfC(d,e,t)),$async$dFI)
case 5:case 4:return B.ap(null,w)}})
return B.aq($async$dFI,w)},
nNd(d){var x
d.f.fJ(M.dr)
x=d.a.c
new A.jfK().$1(x.c)
x.W()},
ow2(d){return new A.jg2(d)},
jfN(d){return A.ow1(d)},
ow1(d){var x=0,w=B.ar(y.H),v,u,t,s,r
var $async$jfN=B.as(function(e,f){if(e===1)return B.ao(f,w)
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
return B.ae(A.mbQ(new A.jg0(t,d),new A.jg1(t,d),new D.e(s).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),v,u,y.H),$async$jfN)
case 2:return B.ap(null,w)}})
return B.aq($async$jfN,w)},
ow3(d){return new A.jg3(d)},
oHf(d){return new I.a5(new A.m4E(d),null)},
mbQ(d,e,f,g,h,i){var x,w,v,u=null
if(B.a2(g,C.aa,y.w).w.a.a<600){x=B.aB(g,!0)
w=B.d(h,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u)
v=d==null?u:d.$1(new A.mcN(x,i))
return E.o5r(e,g,v==null?C.aD:v,w,i)}return E.n0n(new A.mcO(d,h,e,f,i),g,i)},
oCP(d){var x=null,w=d.a.c,v=w.w
w=B.d(new D.e(w.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
w=E.aXU(B.a([d.gx5()],y.p),x,w)
return A.aY7(d.jR(new A.lBS(d,v)),x,!0,w)},
nRD(d){var x,w=null,v=new A.lBt(d),u=v.$3(AQ.r9,new D.e(d.a.c.b.b).j("Previous week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0633\u0627\u0628\u0642","\u524d\u306e\u9031","Vorherige Woche"),-1),t=d.a.c
t=new D.e(t.b.b).p6(t.Q,!0)
x=d.c
x.toString
x=E.c5(x)
return F.D(B.a([u,F.R(B.d(t,w,w,w,w,w,w,w,w,w,(x==null?$.c1():x).b.f,C.a1,w,w,w,w),1),v.$3(AR.r8,new D.e(d.a.c.b.b).j("Next week","\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u062a\u0627\u0644\u064a","\u6b21\u306e\u9031","N\xe4chste Woche"),1)],y.p),C.h,w,C.b,C.j,8,w,w)},
oCN(a2){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h="Hours logged",g="\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629",f="Erfasste Stunden",e=a2.a.c,d=e.Q,a0=e.mp(d),a1=J.kz(7,y.k)
for(x=0;x<7;++x)a1[x]=B.U(B.an(d),B.aw(d),B.aG(d)+x,0,0,0,0)
w=a2.a.c.jc(d)
e=a2.a.c
v=e.b.e
u=AS.vd(e)
e=a2.c
e.toString
e=B.S(e,C.z)
e=e==null?i:e.gR()
t=(e==null?C.x:e).a_(1)
e=a2.c
e.toString
e=E.c5(e)
s=(e==null?$.c1():e).b
e=a2.a.c.b.b
r=new D.e(e).j("Week total","\u0625\u062c\u0645\u0627\u0644\u064a \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u9031\u306e\u5408\u8a08","Wochensumme")
q=new D.e(e).gn7()
p=E.nrS(i,r,i,u.b,i,new D.e(e).pu(w,v),160*C.i.G(t,1,1.6),u.a,q)
q=a2.a.c.b.b
e=y.p
o=B.h(B.a([B.d(new D.e(q).j("Weekly target","\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a","\u9031\u306e\u76ee\u6a19\u6642\u9593","Wochenziel"),i,i,i,i,i,i,i,i,i,s.r,i,i,i,i,i),B.d(new D.e(q).aY(v),i,i,i,i,i,i,i,i,i,s.c,i,i,i,i,i),B.d(new D.e(a2.a.c.b.b).oZ(w,v),i,i,i,i,i,i,i,i,i,s.e,i,i,i,i,i)],e),C.v,i,C.b,C.j,4,C.c)
q=B.a([],e)
if(t>1.4)C.d.D(q,B.a([B.Q(p,i,i),o],e))
else q.push(F.D(B.a([p,F.R(o,1)],e),C.h,i,C.b,C.j,18,i,i))
e=B.a([],y.s)
for(n=0;n<7;++n){m=a1[n]
r=a2.a.c.b.b
e.push(r===H.ao?H.ce[B.b5(m)-1]:new D.e(r).gcs()[B.b5(m)-1])}r=new D.e(a2.a.c.b.b).j(h,g,"\u8a18\u9332\u3057\u305f\u6642\u9593",f)
l=B.a([],y.n)
if(a0.length!==0)for(k=a2.a.c.hp(d),n=0;n<7;++n)l.push(k[n]/60)
r=B.a([new E.MZ(r,l)],y.Q)
l=a2.a.c.b.b
k=new D.e(l).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst")
l=new D.e(l).j(h,g,"\u8a18\u9332\u3057\u305f\u6642\u9593",f)
j=a2.c
j.toString
j=B.S(j,C.z)
j=j==null?i:j.gR()
q.push(E.nrL(k,154+24*C.i.G((j==null?C.x:j).a_(1)-1,0,1),e,l,r,new A.lBs(a2)))
e=A.nRE(a2)
q.push(E.HT(!1,B.d(new D.e(a2.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),A4.aCL,i,e))
return E.FQ(B.h(q,C.k,i,C.b,C.j,16,C.c),!1,i,i,i,i)},
oCM(a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a3.a.c,a1=a0.Q,a2=a0.mp(a1)
a0=a3.c
a0.toString
a0=B.S(a0,C.z)
a0=a0==null?d:a0.gR()
x=(a0==null?C.x:a0).a_(1)>=1.6
if(a2.length===0)return E.bue(d,d,B.d(new D.e(a3.a.c.b.b).j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d))
a0=a3.a.c.pv(a1,a4)
w=y.p
v=B.a([],w)
for(u=a3.a.c.nl(a1),t=u.length,s=0;s<u.length;u.length===t||(0,B.H)(u),++s){r=u[s]
q=new D.e(a3.a.c.b.b).nk(r)
p=a3.a.c
p=new D.e(p.b.b).aY(p.hp(a1)[B.b5(r)-1])
o=B.a([],w)
for(n=C.d.gaN(a2),m=new B.mb(n,new A.lBq(r));m.B();){l=n.gF()
k=a3.a.c.b.b
j=l.a
i=D.aW(j[3],k)
k=new D.e(k).fN(j[5])
h=new D.e(a3.a.c.b.b).fN(j[1])
g=a3.a.c
f=g.b.b===H.ao?"\u060c ":" \xb7 "
g=g.c7(j[4])
e=x?"\n"+new D.e(a3.a.c.b.b).aY(j[1]-j[5]):""
j=x?d:new B.N(new D.e(a3.a.c.b.b).aY(j[1]-j[5]),d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d)
o.push(new E.a2g(new B.N(i,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(k+"\u2013"+h+f+g+e,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),d,j,d,!1,d,!1,d,d))}v.push(new E.a2e(new B.N(q,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),new B.N(p,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d,d),B.h(o,C.k,d,C.b,C.j,0,C.c),d,d,r,d))}return E.nrJ(v,a0,B5.dF,!0,new A.lBr(a3,a1),y.k)},
lBv(d){var x=0,w=B.ar(y.H),v,u,t,s
var $async$lBv=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:t=new B.al(null,y.dc)
s=d.c
s.toString
v=d.a.c.b.b
u=new D.e(v).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen")
x=2
return B.ae(A.mbQ(new A.lBx(d,t),new A.lBy(d,t),new D.e(v).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),s,u,y.y),$async$lBv)
case 2:if(f===!0&&d.c!=null){s=d.c
s.toString
E.n0s(s,new D.e(d.a.c.b.b).j("Entry added","\u0623\u064f\u0636\u064a\u0641 \u0627\u0644\u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0\u3057\u307e\u3057\u305f","Eintrag hinzugef\xfcgt"),null,null)}return B.ap(null,w)}})
return B.aq($async$lBv,w)},
nRE(d){return new A.lBz(d)},
oCO(a9){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null,i="Fieldwork Studio",h="Theme",g="\u0627\u0644\u0645\u0638\u0647\u0631",f="Erscheinungsbild",e="System",d="\u0627\u0644\u0646\u0638\u0627\u0645",a0="\u30b7\u30b9\u30c6\u30e0",a1="Anzeigedichte",a2="Standard",a3="Weekly target",a4="\u0627\u0644\u0647\u062f\u0641 \u0627\u0644\u0623\u0633\u0628\u0648\u0639\u064a",a5="Wochenziel",a6=a9.a.c.b,a7=B.d(new D.e(a6.b).j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),a8=y.p
a7=E.aXU(B.a([a9.gx5()],a8),j,a7)
x=a9.a.c
w=B.d(new D.e(x.b.b).j("Account","\u0627\u0644\u062d\u0633\u0627\u0628","\u30a2\u30ab\u30a6\u30f3\u30c8","Konto"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
x=x.cZ("maya")
v=B.d(a9.a.c.cZ("maya"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
u=a9.a.c.b.b
w=E.X_(B.a([E.HU(!1,j,new E.WW(x,30,j,j),j,!1,j,j,B.d(new D.e(u).j(i,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",i),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),v,j),E.HU(!0,j,AV.G5,new A.lBJ(a9),!1,!1,j,j,B.d(new D.e(u).j("Sign out","\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8","Abmelden"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j)],a8),w,j,j)
u=B.a([],a8)
x=a9.c
x.toString
if(B.a2(x,C.aa,y.w).w.a.a<600){x=a9.c
x.toString
x=B.S(x,C.z)
x=x==null?j:x.gR()
x=(x==null?C.x:x).a_(1)>1.4}else x=!1
v=a9.a
t=a6.a
if(x){x=new D.e(v.c.b.b).j(h,g,"\u30c6\u30fc\u30de",f)
v=B.a([],y.K)
for(s=y.Y,r=0;r<3;++r){q=L.ix[r]
p=new D.e(a9.a.c.b.b)
v.push(new E.qo(q,new B.N([p.j(e,d,a0,e),p.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),p.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][q.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aY9(v,x,new A.lBK(a6),t,y.h))}else{x=v.c.b.b
v=B.d(new D.e(x).j(h,g,"\u30c6\u30fc\u30de",f),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
x=new D.e(x).j(h,g,"\u30c6\u30fc\u30de",f)
s=B.a([],y.A)
for(p=y.q,r=0;r<3;++r){q=L.ix[r]
o=new D.e(a9.a.c.b.b)
s.push(new E.qS(q,new B.N([o.j(e,d,a0,e),o.j("Light","\u0641\u0627\u062a\u062d","\u30e9\u30a4\u30c8","Hell"),o.j("Dark","\u062f\u0627\u0643\u0646","\u30c0\u30fc\u30af","Dunkel")][q.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),p))}C.d.D(u,B.a([new E.N_(v,!0,j,j),E.eBe(j,new A.lBL(a6),s,x,t,y.h)],a8))}x=a9.a.c.b.b
v=new D.e(x).j("Text size","\u062d\u062c\u0645 \u0627\u0644\u0646\u0635","\u6587\u5b57\u30b5\u30a4\u30ba","Textgr\xf6\xdfe")
t=a6.d
if(t==null)t=0
s=y.G
x=B.a([new E.qo(0,B.d(new D.e(x).j(e,d,a0,e),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s)],y.ae)
for(p=[1,1.5,2],r=0;r<3;++r){n=p[r]
o=new D.e(a9.a.c.b.b)
m=o.dL(C.i.a3(n*100))
l=m+"%"
x.push(new E.qo(n,new B.N(o.j(l,m+"\u066a",l,m+"\xa0%"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aY9(x,v,new A.lBM(a6),t,y.cb))
x=new D.e(a9.a.c.b.b).j("Language","\u0627\u0644\u0644\u063a\u0629","\u8a00\u8a9e","Sprache")
v=a6.b
t=B.a([],y.r)
for(s=y.x,r=0;r<4;++r){k=H.i9[r]
t.push(new E.qo(k,new B.N(k.c,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s))}u.push(E.aY9(t,x,new A.lBN(a6),v,y.aV))
u.push(new E.N_(B.d(new D.e(a9.a.c.b.b).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",a1),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),!0,j,j))
x=a9.a.c.b.b
v=new D.e(x).j("Density","\u0627\u0644\u0643\u062b\u0627\u0641\u0629","\u8868\u793a\u5bc6\u5ea6",a1)
t=a6.c
s=y.V
u.push(E.eBe(j,new A.lBO(a6),B.a([new E.qS(!1,B.d(new D.e(x).j(a2,"\u0642\u064a\u0627\u0633\u064a\u0629","\u6a19\u6e96",a2),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s),new E.qS(!0,B.d(new D.e(x).j("Compact","\u0645\u062f\u0645\u062c\u0629","\u30b3\u30f3\u30d1\u30af\u30c8","Kompakt"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),s)],y.a),v,t,y.y))
u=E.FQ(B.h(u,C.k,j,C.b,C.j,10,C.c),!1,j,j,j,j)
t=a9.a.c.b.b
v=B.d(new D.e(t).j(a3,a4,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a5),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
s=a6.e
s=E.FQ(B.h(B.a([new E.N_(v,!0,j,j),B.Q(E.nrR(new A.lBP(a9),j,60,5,new A.lBQ(a6),new D.e(t).j(a3,a4,"\u9031\u306e\u76ee\u6a19\u6642\u9593",a5),1,s/60),j,j)],a8),C.k,j,C.b,C.j,8,C.c),!1,j,j,j,j)
t=a9.a.c.b.b
v=B.d(new D.e(t).j("About Stint","\u062d\u0648\u0644 \u0633\u062a\u0646\u062a","Stint\u306b\u3064\u3044\u3066","\xdcber Stint"),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j)
return A.aY7(new B.a7(C.N,j,1,new B.t(AU.jX,B.h(B.a([w,u,s,E.X_(B.a([E.HU(!1,j,j,j,!1,j,j,j,B.d(new D.e(t).j("A shared task list and timesheet for Fieldwork Studio.","\u0642\u0627\u0626\u0645\u0629 \u0645\u0647\u0627\u0645 \u0648\u0633\u062c\u0644 \u0648\u0642\u062a \u0645\u0634\u062a\u0631\u0643 \u0644\u0641\u0631\u064a\u0642 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643.","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u306e\u30c1\u30fc\u30e0\u3067\u5171\u6709\u3059\u308b\u30bf\u30b9\u30af\u30ea\u30b9\u30c8\u3068\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8\u3002","Gemeinsame Aufgabenliste und Stundenzettel f\xfcr das Fieldwork Studio."),j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),j)],a8),v,j,j)],a8),C.k,j,C.b,C.j,15,C.c),j),j),j,!0,a7)},
oF7(d){var x=null,w=d.a.c.b.b,v=B.d(new D.e(w).j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
v=E.aXU(B.a([d.Th(Ax.ow,new D.e(w).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),d.gip()),new I.cp(d.gx5(),d.z)],y.p),x,v)
return A.aY7(d.jR(new A.lOP(d)),x,!0,v)},
oEo(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i=null,h=d.c
h.toString
h=E.c5(h)
x=(h==null?$.c1():h).a
h=d.c
h.toString
h=E.c5(h)
w=(h==null?$.c1():h).b
h=d.a.c
v=h.z.a[4]
u=h.jk("maya")
h=u==null
t=!h&&v!=null
s=d.a.c.gj7()
r=B.aN(s).l("aV<1>")
q=B.aL(new B.aV(s,new A.lIX(v),r),r.l("b7.E"))
s=new A.lIZ(d,t,q)
r=new A.lJ1(d,v,w,x)
p=E.qT(x,x.k1,10)
if(d.a.c.b.b===H.ao)o=0
else{o=d.c
o.toString
o=B.S(o,C.z)
o=o==null?i:o.gR()
o=(o==null?C.x:o).a_(2)}o=B.eE(new E.pE(t,9,i,Ap.nz),new B.p(0,o),!0)
n=d.a
n=t?new D.e(n.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"):new D.e(n.c.b.b).j("Timer stopped","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u0645\u062a\u0648\u0642\u0651\u0641","\u30bf\u30a4\u30de\u30fc\u505c\u6b62\u4e2d","Timer gestoppt")
m=x.k2
l=y.p
n=F.D(B.a([o,new F.at(1,C.R,B.d(n,Aq.m9,i,i,i,i,i,i,i,i,w.r.u(m),i,i,i,i,i),i)],l),C.h,i,C.b,C.j,8,i,i)
h=h?i:u.a
o=v==null
k=d.a
if(o)r=r.$1(k.c.a.e.$0())
else{k=k.c.jv(C.eJ)
k=O.ll(new A.lIY(r),d.a.c.a.e.$0(),k,y.k)
r=k}r=B.a([n,new A.cku(h,r,i)],l)
if(!o)r.push(B.d(new D.e(d.a.c.b.b).os(v.a),i,i,i,i,i,i,i,i,i,w.e.u(m),i,i,i,i,i))
h=B.h(r,C.v,i,C.b,C.j,5,C.c)
r=B.a([],l)
if(t){o=d.a.c
r.push(E.HT(!1,B.d(new D.e(o.b.b).j("Stop","\u0625\u064a\u0642\u0627\u0641","\u505c\u6b62","Stoppen"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),G.dDR,Y.hI,o.gou()))}if(t){if(q.length===0)s=i
r.push(E.jw(B.d(new D.e(d.a.c.b.b).j("Switch task","\u062a\u0628\u062f\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u5207\u308a\u66ff\u3048","Aufgabe wechseln"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),i,!1,Y.i1,s))}else{if(q.length===0)s=i
r.push(E.HT(!1,B.d(new D.e(d.a.c.b.b).j("Start a timer","\u0628\u062f\u0621 \u0645\u0624\u0642\u0651\u062a","\u30bf\u30a4\u30de\u30fc\u3092\u958b\u59cb","Timer starten"),i,i,i,i,i,i,i,i,i,i,i,i,i,i,i),A4.aCM,Y.hI,s))}j=t?Am.tr(C.d.gai(r),i,i,6,C.d.gb6(r),8):F.D(B.a([F.R(C.d.gcN(r),1)],l),C.h,i,C.b,C.j,0,i,i)
s=d.a
if(t){s=s.c.b.b
s=D.aW(u.b,s)}else s=new D.e(s.c.b.b).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe")
s=B.a([B.d(s,i,i,i,i,i,i,i,i,i,w.b,i,i,i,i,i)],l)
if(t)s.push(B.d(d.a.c.c7(u.d),i,i,i,i,i,i,i,i,i,w.e,i,i,i,i,i))
else if(q.length===0)s.push(B.d(new D.e(d.a.c.b.b).j("No open tasks to track.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0644\u0644\u062a\u0648\u0642\u064a\u062a.","\u8a08\u6e2c\u3067\u304d\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Keine offenen Aufgaben zum Erfassen."),i,i,i,i,i,i,i,i,i,w.e,i,i,i,i,i))
return B.h(B.a([new E.jn(p,new B.n(A3.f5,h,i),An.lc),B.h(s,C.v,L.jh,C.b,C.j,4,C.c),j],l),C.k,i,C.cU,C.j,12,C.c)},
oDL(d,e){var x,w,v,u,t=null,s=d.c
s.toString
s=E.c5(s)
if(s==null)s=$.c1()
x=d.a.c
w=x.z.a[4]
w=w==null?t:w.b
v=e.a
u=w===v
x=B.a([D.aW(e.b,x.b.b),x.c7(e.d)],y.s)
if(u)x.push(new D.e(d.a.c.b.b).j("Running timer","\u0627\u0644\u0645\u0624\u0642\u0651\u062a \u064a\u0639\u0645\u0644","\u30bf\u30a4\u30de\u30fc\u8a08\u6e2c\u4e2d","Timer l\xe4uft"))
return N.bC(t,!1,new A.lFZ(e,s.a,d,u),e.y,t,!0,t,!0,t,t,!1,new I.ay("plan-"+v,y.O),!0,C.r,!1,t,t,t,new A.lG_(d,e),t,K.em,!1,t,C.d.aD(x,", "),t,t,t,t)},
nRY(d,e,f,g,h){var x,w=null,v=d.c
v.toString
v=E.c5(v)
x=(v==null?$.c1():v).b
v=B.d(f,w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return B.h(B.a([new E.a2h(v,w,w,w),E.FQ(h.length===0?B.d(g,w,w,w,w,w,w,w,w,w,x.d,w,w,w,w,w):new I.a5(new A.lH3(x,e,h,d),w),!1,w,w,w,w)],y.p),C.k,w,C.b,C.j,0,C.c)},
eww(d,e,f,g){var x,w,v,u,t=null,s=d.q(y.D)
s=B.bf(t,t,t,t,t,t,t,t,t,(s==null?C.bt:s).w.I(f),e)
x=d.q(y.I).w
w=B.cY(d)
v=B.S(d,C.z)
v=v==null?t:v.gR()
u=B.cy(t,w,t,t,s,C.W,x,t,v==null?C.x:v,C.Q)
u.jZ(g)
s=u.b
x=s.c
s=s.a.c.gaX()
u.m()
return new B.E(x,s)},
oQg(d,e,f){var x,w,v,u
if(d.length<3)return d
x=Math.abs(d[1].b-d[0].b)
w=x<=0?1:C.q.G(C.i.cd(e/x),1,d.length)
v=B.a([],f.l("o<+(0,r)>"))
for(u=0;u<d.length;++u)if(C.q.a5(u,w)===0)v.push(d[u])
return v},
mZE(d){var x=0,w=B.ar(y.l),v
var $async$mZE=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:x=3
return B.ae(E.o_y(),$async$mZE)
case 3:v=new A.bRm(d,null)
x=1
break
case 1:return B.ap(v,w)}})
return B.aq($async$mZE,w)},
nlq(d){return Ae.zH(new A.md8(d),C.ac,null,C.ac,y.H)},
cjw:function cjw(d,e,f){this.c=d
this.d=e
this.a=f},
c0g:function c0g(){var _=this
_.e=_.d=$
_.c=_.a=null},
iFj:function iFj(d){this.a=d},
iFk:function iFk(d){this.a=d},
iFT:function iFT(d){this.a=d},
iFU:function iFU(d){this.a=d},
iKQ:function iKQ(d){this.a=d},
iKt:function iKt(d,e){this.a=d
this.b=e},
iIK:function iIK(d){this.a=d},
iIz:function iIz(d,e){this.a=d
this.b=e},
iIA:function iIA(d,e){this.a=d
this.b=e},
iIB:function iIB(d,e){this.a=d
this.b=e},
iIC:function iIC(d,e){this.a=d
this.b=e},
iID:function iID(d,e){this.a=d
this.b=e},
iIE:function iIE(d,e){this.a=d
this.b=e},
iIF:function iIF(d,e){this.a=d
this.b=e},
iIG:function iIG(d,e){this.a=d
this.b=e},
iII:function iII(d,e){this.a=d
this.b=e},
iIJ:function iIJ(d,e){this.a=d
this.b=e},
ckr:function ckr(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
lAO:function lAO(d){this.a=d},
duf:function duf(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
kgo:function kgo(d){this.a=d},
kgG:function kgG(d){this.a=d},
jg7:function jg7(d){this.a=d},
jg6:function jg6(d){this.a=d},
jg5:function jg5(d){this.a=d},
jg4:function jg4(d){this.a=d},
jfJ:function jfJ(d){this.a=d},
jfI:function jfI(d){this.a=d},
jfH:function jfH(d,e){this.a=d
this.b=e},
jfF:function jfF(){},
jfE:function jfE(d,e){this.a=d
this.b=e},
jfD:function jfD(d,e){this.a=d
this.b=e},
jfG:function jfG(d){this.a=d},
jft:function jft(d){this.a=d},
jfs:function jfs(d){this.a=d},
jfu:function jfu(d){this.a=d},
jfv:function jfv(d){this.a=d},
jfr:function jfr(){},
jfw:function jfw(d,e){this.a=d
this.b=e},
jfq:function jfq(d){this.a=d},
jfx:function jfx(d,e){this.a=d
this.b=e},
jfp:function jfp(d){this.a=d},
jfy:function jfy(d,e,f){this.a=d
this.b=e
this.c=f},
jfL:function jfL(d,e){this.a=d
this.b=e},
jfM:function jfM(d,e){this.a=d
this.b=e},
jfz:function jfz(d,e){this.a=d
this.b=e},
jfk:function jfk(d){this.a=d},
jfl:function jfl(){},
jfm:function jfm(d,e,f){this.a=d
this.b=e
this.c=f},
jfj:function jfj(d,e,f){this.a=d
this.b=e
this.c=f},
jfn:function jfn(d,e){this.a=d
this.b=e},
jfo:function jfo(d,e){this.a=d
this.b=e},
jfi:function jfi(d,e){this.a=d
this.b=e},
jfh:function jfh(d,e){this.a=d
this.b=e},
jfB:function jfB(d){this.a=d},
jfA:function jfA(d,e){this.a=d
this.b=e},
jfC:function jfC(d,e,f){this.a=d
this.b=e
this.c=f},
jg2:function jg2(d){this.a=d},
jfK:function jfK(){},
jg3:function jg3(d){this.a=d},
jg1:function jg1(d,e){this.a=d
this.b=e},
jfY:function jfY(d,e){this.a=d
this.b=e},
jfW:function jfW(d,e,f){this.a=d
this.b=e
this.c=f},
jfS:function jfS(d,e){this.a=d
this.b=e},
jfR:function jfR(d,e){this.a=d
this.b=e},
jfT:function jfT(d,e){this.a=d
this.b=e},
jfQ:function jfQ(d,e){this.a=d
this.b=e},
jfU:function jfU(d,e){this.a=d
this.b=e},
jfP:function jfP(d,e){this.a=d
this.b=e},
jfV:function jfV(d,e){this.a=d
this.b=e},
jfO:function jfO(d,e){this.a=d
this.b=e},
jg0:function jg0(d,e){this.a=d
this.b=e},
jfZ:function jfZ(d,e){this.a=d
this.b=e},
jg_:function jg_(d,e,f){this.a=d
this.b=e
this.c=f},
jfX:function jfX(d){this.a=d},
m4E:function m4E(d){this.a=d},
mcN:function mcN(d,e){this.a=d
this.b=e},
mcO:function mcO(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
mcf:function mcf(d,e){this.a=d
this.b=e},
mcg:function mcg(d){this.a=d},
lBS:function lBS(d,e){this.a=d
this.b=e},
lBR:function lBR(d,e){this.a=d
this.b=e},
lBt:function lBt(d){this.a=d},
lBu:function lBu(d,e){this.a=d
this.b=e},
lBs:function lBs(d){this.a=d},
lBr:function lBr(d,e){this.a=d
this.b=e},
lBq:function lBq(d){this.a=d},
lBz:function lBz(d){this.a=d},
lBy:function lBy(d,e){this.a=d
this.b=e},
lBx:function lBx(d,e){this.a=d
this.b=e},
lBw:function lBw(d,e){this.a=d
this.b=e},
lBJ:function lBJ(d){this.a=d},
lBI:function lBI(d){this.a=d},
lBA:function lBA(d){this.a=d},
lBB:function lBB(d){this.a=d},
lBK:function lBK(d){this.a=d},
lBH:function lBH(d,e){this.a=d
this.b=e},
lBL:function lBL(d){this.a=d},
lBG:function lBG(d,e){this.a=d
this.b=e},
lBM:function lBM(d){this.a=d},
lBF:function lBF(d,e){this.a=d
this.b=e},
lBN:function lBN(d){this.a=d},
lBE:function lBE(d,e){this.a=d
this.b=e},
lBO:function lBO(d){this.a=d},
lBD:function lBD(d,e){this.a=d
this.b=e},
lBP:function lBP(d){this.a=d},
lBQ:function lBQ(d){this.a=d},
lBC:function lBC(d,e){this.a=d
this.b=e},
aU1:function aU1(d,e){this.c=d
this.a=e},
c0J:function c0J(){this.d=$
this.c=this.a=null},
iOT:function iOT(d){this.a=d},
iOD:function iOD(d){this.a=d},
iO4:function iO4(d,e){this.a=d
this.b=e},
iOE:function iOE(d){this.a=d},
iO3:function iO3(d,e){this.a=d
this.b=e},
iOF:function iOF(d){this.a=d},
iO2:function iO2(d,e){this.a=d
this.b=e},
lOP:function lOP(d){this.a=d},
lNQ:function lNQ(d){this.a=d},
lNt:function lNt(){},
lNu:function lNu(d){this.a=d},
lNv:function lNv(d,e){this.a=d
this.b=e},
lNw:function lNw(d){this.a=d},
lO_:function lO_(){},
lIX:function lIX(d){this.a=d},
lIZ:function lIZ(d,e,f){this.a=d
this.b=e
this.c=f},
lJ0:function lJ0(d,e){this.a=d
this.b=e},
lJ_:function lJ_(d,e){this.a=d
this.b=e},
lJ1:function lJ1(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lIY:function lIY(d){this.a=d},
lG_:function lG_(d,e){this.a=d
this.b=e},
lFZ:function lFZ(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lH3:function lH3(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
lH4:function lH4(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
lH5:function lH5(){},
cku:function cku(d,e,f){this.c=d
this.d=e
this.a=f},
elh:function elh(d,e){var _=this
_.d=$
_.c0$=d
_.ak$=e
_.c=_.a=null},
epm:function epm(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.a=h},
lVZ:function lVZ(d){this.a=d},
lVX:function lVX(d,e){this.a=d
this.b=e},
lVS:function lVS(d,e,f){this.a=d
this.b=e
this.c=f},
lVT:function lVT(){},
lVU:function lVU(d,e){this.a=d
this.b=e},
lVV:function lVV(){},
lVW:function lVW(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
drA:function drA(d,e,f){this.c=d
this.d=e
this.a=f},
ixu:function ixu(d){this.a=d},
ixl:function ixl(){},
ixm:function ixm(d,e){this.a=d
this.b=e},
ixn:function ixn(){},
ixo:function ixo(){},
ixt:function ixt(d){this.a=d},
ixp:function ixp(d,e,f){this.a=d
this.b=e
this.c=f},
ixq:function ixq(){},
ixs:function ixs(d,e){this.a=d
this.b=e},
ixr:function ixr(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
brG:function brG(d,e,f,g,h,i){var _=this
_.d=$
_.e=d
_.f=e
_.r=!1
_.w=f
_.x=g
_.y=h
_.z=i
_.c=_.a=null},
m0A:function m0A(){},
m0i:function m0i(d){this.a=d},
m00:function m00(d){this.a=d},
m01:function m01(d){this.a=d},
m02:function m02(d){this.a=d},
m1g:function m1g(d,e){this.a=d
this.b=e},
lZU:function lZU(d){this.a=d},
lZF:function lZF(d){this.a=d},
lYr:function lYr(d){this.a=d},
lYp:function lYp(d){this.a=d},
lYq:function lYq(d){this.a=d},
lYs:function lYs(d,e,f){this.a=d
this.b=e
this.c=f},
bRm:function bRm(d,e){this.c=d
this.a=e},
d8Z:function d8Z(d){var _=this
_.d=$
_.e=d
_.c=_.a=null},
hJf:function hJf(d){this.a=d},
hJh:function hJh(d){this.a=d},
hJr:function hJr(d){this.a=d},
hIW:function hIW(d){this.a=d},
hIC:function hIC(d){this.a=d},
hIX:function hIX(d){this.a=d},
hIB:function hIB(d){this.a=d},
hIV:function hIV(d,e){this.a=d
this.b=e},
hID:function hID(d){this.a=d},
hIE:function hIE(d){this.a=d},
md8:function md8(d){this.a=d},
cmG:function cmG(d,e){this.c=d
this.a=e},
cqX:function cqX(){},
aY7(d,e,f,g){return new E.QL(d,g,e,f,null)},
n88(d,e,f,g,h,i,j){return new E.QM(g,i,j,d,h,!0,e,null,null,f,null)}},Aa,A_,I,Ab,V,T,Ac,Ad,Ae,G,D,O,Af,L,Ag,U,A0,Ah,Ai,P,H,E,A1,Aj,W,Q,Ak,A2,Al,Am,X,An,A3,Ao,Ap,Aq,Y,Ar,A4,As,Z,N,At,Au,Av,R,S,A5,Aw,Ax,Ay,Az,AA,AB,AC,AD,AE,AF,AG,AH,AI,AJ,A6,AK,A7,AL,K,AM,F,M,AN,AO,AP,AQ,AR,AS,AT,AU,AV,AW,AX,AY,AZ,B_,B0,B1,B2,B3,B4,B5,B6,A8,A9
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[31],A)
Aa=c[372]
A_=c[615]
I=c[362]
Ab=c[1003]
V=c[457]
T=c[361]
Ac=c[770]
Ad=c[1013]
Ae=c[355]
G=c[992]
D=c[246]
O=c[241]
Af=c[185]
L=c[991]
Ag=c[390]
U=c[192]
A0=c[280]
Ah=c[387]
Ai=c[222]
P=c[331]
H=c[988]
E=c[57]
A1=c[520]
Aj=c[314]
W=c[353]
Q=c[221]
Ak=c[994]
A2=c[285]
Al=c[993]
Am=c[178]
X=c[211]
An=c[1023]
A3=c[693]
Ao=c[356]
Ap=c[1020]
Aq=c[1021]
Y=c[1022]
Ar=c[1005]
A4=c[1017]
As=c[943]
Z=c[367]
N=c[348]
At=c[999]
Au=c[171]
Av=c[901]
R=c[330]
S=c[373]
A5=c[75]
Aw=c[218]
Ax=c[1019]
Ay=c[997]
Az=c[995]
AA=c[996]
AB=c[726]
AC=c[998]
AD=c[1009]
AE=c[255]
AF=c[1014]
AG=c[895]
AH=c[264]
AI=c[1012]
AJ=c[625]
A6=c[315]
AK=c[1011]
A7=c[1004]
AL=c[210]
K=c[365]
AM=c[303]
F=c[360]
M=c[382]
AN=c[117]
AO=c[276]
AP=c[237]
AQ=c[1015]
AR=c[1016]
AS=c[229]
AT=c[1010]
AU=c[433]
AV=c[1018]
AW=c[202]
AX=c[336]
AY=c[1006]
AZ=c[1007]
B_=c[1008]
B0=c[466]
B1=c[712]
B2=c[1001]
B3=c[514]
B4=c[1000]
B5=c[638]
B6=c[1002]
A8=c[311]
A9=c[384]
A.aXY.prototype={
h(d){var x,w=this,v=null,u=E.c5(d)
if(u==null)u=$.c1()
x=u.a
return P.qC(!1,w.c,v,new A.ezs(w,u,x),new A.ezt(w),v,new A.ezu(u,x),new A.ezv(w),new A.ezw(),320,v,v,v,v)}}
A.cjw.prototype={
p(){return new A.c0g()}}
A.c0g.prototype={
aL(){var x,w,v,u,t,s=this
s.aQ()
x=s.a.c.a.c
w=x.as
v=w==null?null:w.b
w=v==null
if(w)u=""
else{u=x.b.b
u=D.aW(v.b,u)}t=$.a4()
s.d!==$&&B.dY()
s.d=new F.cC(new B.dF(u,C.cJ,C.bF),t)
if(w)x=""
else{x=x.b.b
x=D.aW(v.c,x)}s.e!==$&&B.dY()
s.e=new F.cC(new B.dF(x,C.cJ,C.bF),t)},
m(){var x,w=this.d
w===$&&B.q()
x=$.a4()
w.k1$=x
w.id$=0
w=this.e
w===$&&B.q()
w.k1$=x
w.id$=0
this.S()},
ciC(){var x=this,w=null,v=x.a
if(v.c.a.c.jF(v.d).length===0)return E.bue(w,w,B.d(new D.e(x.a.c.a.c.b.b).j("No comments on this task yet.","\u0644\u0627 \u062a\u0639\u0644\u064a\u0642\u0627\u062a \u0639\u0644\u0649 \u0647\u0630\u0647 \u0627\u0644\u0645\u0647\u0645\u0629 \u0628\u0639\u062f.","\u3053\u306e\u30bf\u30b9\u30af\u306b\u306f\u307e\u3060\u30b3\u30e1\u30f3\u30c8\u304c\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Kommentare zu dieser Aufgabe."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
v=x.a
return new O.qL(v.c.a.c,v.d,new A.iFj(x),new A.iFk(x),L.lu,w)},
b67(){return new AL.t8(new A.iFT(this),new A.iFU(this),null)},
cf(){var x=0,w=B.ar(y.H),v=this
var $async$cf=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:x=2
return B.ae(v.a.c.cI(),$async$cf)
case 2:if(e&&v.c!=null)v.a.c.a.c.fg(null)
return B.ap(null,w)}})
return B.aq($async$cf,w)},
h(d){return new B.bx(new A.iKQ(this),null,this.a.c.a.c,null)}}
A.ckr.prototype={
h(d){var x=null,w=this.c,v=this.d
return B.h(B.a([new E.N_(B.d(w,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),!0,x,x),E.ns7(new A.lAO(this),w,new N.ew(C.q.ct(v,60),C.q.a5(v,60),0))],y.p),C.v,x,C.b,C.j,5,C.c)}}
A.duf.prototype={
h(d){var x=this.d.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),w=this.c,v=w.b,u=B.U(2020,1,1,0,0,0,0),t=B.U(2040,12,31,0,0,0,0)
return E.nrP($.dp(),this.e,u,x,t,w.gqJ(),v.f)}}
A.aU1.prototype={
p(){return new A.c0J()}}
A.c0J.prototype={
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
h(d){return new B.bx(new A.iOT(this),null,this.gc3(),null)}}
A.cku.prototype={
p(){return new A.elh(null,null)}}
A.elh.prototype={
grE(){var x,w=this,v=w.d
if(v===$){x=B.cT(null,null,0,null,1,1,w)
w.d!==$&&B.aK()
w.d=x
v=x}return v},
an(d){var x,w,v=this
v.ar(d)
if(v.a.c!=d.c){x=v.c
x.toString
x=N.bS(x)===K.ab}else x=!1
if(x){x=v.grE()
x.st(0.35)
w=v.c
w.toString
w=E.c5(w);(w==null?$.c1():w).z.d.aB6(x,1)}},
h(d){return new B.de(this.grE(),!1,this.a.d,null)},
m(){this.grE().m()
this.by1()}}
A.epm.prototype={
h(d){return new I.a5(new A.lVZ(this),null)},
ciD(a2,a3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i=null,h="Open tasks",g="\u0627\u0644\u0645\u0647\u0627\u0645 \u0627\u0644\u0645\u0641\u062a\u0648\u062d\u0629",f="Offene Aufgaben",e="Hours this week",d="\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639",a0="Stunden diese Woche",a1=E.c5(a2)
if(a1==null)a1=$.c1()
x=a1.b
w=a1.a.k2
v=x.a.u(w)
u=j.c
t=u.aY(j.e)
s=(a3.b-10)/2
r=s>=150?16:10
q=s-2*r
p=u.dL(j.d)
o=x.r.u(w)
x=y.s
w=y.Z
n=new B.b2(B.a([u.j(h,g,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",f),u.j(e,d,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",a0)],x),new A.lVS(a2,o,q),w).bT(0,new A.lVT())
m=B.a([p],x)
C.d.D(m,B.a(t.split(" "),x))
l=new B.b2(m,new A.lVU(a2,v),w).bT(0,new A.lVV())
x=new A.lVW(a1,r,n,o,q>l?q:l,v)
k=new A.drA(u,j.f,i)
w=y.p
w=B.a([R.lT(i,B.a([new R.fu(i,i,B.a([x.$3("tasks",u.j(h,g,"\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af",f),p),A1.iH,new A5.aP2(S.m7,x.$3("hours",u.j(e,d,"\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593",a0),t),i)],w))],y.S),G.e4w,S.dC,S.a0G)],w)
if(a3.d<1/0)w.push(F.R(k,1))
else{x=B.S(a2,C.z)
x=x==null?i:x.gR()
w.push(new B.u(i,108*C.i.G((x==null?C.x:x).a_(1),1,2),k,i))}return B.h(w,C.k,i,C.b,C.j,10,C.c)}}
A.drA.prototype={
h(d){return new I.a5(new A.ixu(this),null)},
ciB(a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1=this,a2=null,a3=E.c5(a4)
if(a3==null)a3=$.c1()
x=a3.a
w=x.k2
v=x.k1
u=x.cy
if(v.cO()>0.4)u=Au.rL(u,B.a([v],y.bT),3)
t=a3.b.r.u(w.C(0.78))
v=$.dp()
s=B.U(B.an(v),B.aw(v),B.aG(v)+(1-B.b5(v)),0,0,0,0)
v=B.a([],y.g)
for(r=0;r<7;++r)v.push(B.U(B.an(s),B.aw(s),B.aG(s)+r,0,0,0,0))
q=C.d.ei(v,new A.ixl())
p=a1.c
o=y.cd
n=o.l("cs.E")
m=B.aL(new B.b2(v,p.gcLG(),o),n)
l=new B.b2(m,new A.ixm(a4,t),B.aN(m).l("b2<1,r>")).bT(0,new A.ixn())
k=A.eww(a4,p.dL(0),t,1/0).b
j=a1.d
i=C.d.aM(j,0,new A.ixo())
h=new A.ixt(a1)
g=N.Tu(1,!0,i/60,0,0,a5).BW(N.T(a4),a5)
f=new B.b2(g,new A.ixp(a4,h,t),B.aN(g).l("b2<1,r>")).bT(0,new A.ixq())+8
g=p.j("Hours this week","\u0633\u0627\u0639\u0627\u062a \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u4f5c\u696d\u6642\u9593","Stunden diese Woche")
o=B.aL(new B.b2(v,p.gcLC(),o),n)
p=p.j("Hours logged","\u0627\u0644\u0633\u0627\u0639\u0627\u062a \u0627\u0644\u0645\u0633\u062c\u0651\u0644\u0629","\u8a18\u9332\u3057\u305f\u6642\u9593","Erfasste Stunden")
n=B.a([],y.e)
for(j=I.a_(j,0,y.bL),e=J.P(j.a),j=j.b,d=new I.a0(e,j);d.B();){a0=d.c
a0=a0>=0?new B.v(j+a0,e.gF()):B.M(B.Y())
n.push(new N.cG(a0.a,a0.b/60))}return N.kS(!1,new A.ixr(a1,x,i,k,t,w,f,q,u,l,m,v,a3),o,C.w,a2,new A.ixs(a1,v),h,K.bI,a2,a2,a2,new B.af(12+f,10+k/2,12,12+k),K.hj,g,a2,B.a([new N.dd(p,n)],y.aa),a5,a2,K.eQ,!0,a2)}}
A.brG.prototype={
gfh(){var x=this.d
return x===$?this.d=Af.zK(new A.m0A()):x},
m(){var x=this.f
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
return B.ae(E.n0n(new A.m0i(r),p,y.y),$async$cI)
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
bw(d){return this.bmI(d)},
bmI(d){var x=0,w=B.ar(y.H),v,u=this,t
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
du(d){return this.cHr(d)},
cHr(d){var x=0,w=B.ar(y.H),v,u=this,t
var $async$du=B.as(function(e,f){if(e===1)return B.ao(f,w)
for(;;)switch(x){case 0:t=u.a.c.as
t=t==null?null:t.b.a
if(t===d.a){x=1
break}x=3
return B.ae(u.cI(),$async$du)
case 3:if(f&&u.c!=null)u.a.c.fg(d)
case 1:return B.ap(v,w)}})
return B.aq($async$du,w)},
UR(){var x=this,w=x.a.c,v=!1
if(w.f)if(w.r===H.d7){w=w.as
w=(w==null?null:w.ghY())===!0&&x.a.c.jy()}else w=v
else w=v
if(w){Ai.wr()
w=x.gfh()
v=x.c
v.toString
w=$.aE.CW$.x.v(0,w.c)
if(w==null)w=v
E.n0s(w,new D.e(x.a.c.b.b).j("Changes saved","\u062d\u064f\u0641\u0638\u062a \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3057\u305f","\xc4nderungen gespeichert"),null,null)}},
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
w.push(new P.bV([t.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),t.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),t.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),t.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u.a],p,p,new A.m1g(q,u),p,C.ap,p,!0,p))}w.push(new P.bV(new D.e(q.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),p,p,A.nRE(q),p,C.ap,p,!0,p))
w.push(new P.bV(new D.e(q.a.c.b.b).j("Take the tour","\u0628\u062f\u0621 \u0627\u0644\u062c\u0648\u0644\u0629","\u30c4\u30a2\u30fc\u3092\u59cb\u3081\u308b","Tour starten"),p,p,q.gip(),p,C.ap,p,!0,p))
t=q.a.c
if(t.as!=null){t=new D.e(t.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern")
s=q.c
s.toString
r=U.et()
w.push(new P.bV(t,p,p,q.gUQ(),p,C.ap,A0.ie(s,new B.cH(C.cT,!U.et(),!1,!1,r,C.aO),!0),!0,p))}E.o5s(w,x,o)},
Th(d,e,f){var x=null
return E.ns8(E.Ka(B.b6(d,x,x,x,x,x,x,x,x,x,x,17,x,x),f,x,e,x),e)},
gx5(){var x,w,v,u=this,t="Commands",s=u.c
s.toString
s=B.a2(s,C.aa,y.w).w
x=u.gkT()
w=u.a
if(s.a.a<600)s=u.Th(A_.h4,new D.e(w.c.b.b).j(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle"),x)
else{s=new D.e(w.c.b.b).j(t,"\u0627\u0644\u0623\u0648\u0627\u0645\u0631","\u30b3\u30de\u30f3\u30c9","Befehle")
w=u.c
w.toString
v=U.et()
x=u.Th(Al.r6,s+"  "+A0.ie(w,new B.cH(C.fa,!U.et(),!1,!1,v,C.aO),!0),x)
s=x}return s},
jR(d){var x,w,v,u,t,s=null,r=this.a.c
switch(r.y.a){case 1:r=d.$0()
break
case 2:x=r.b.b
w=B.d(new D.e(x).j("Couldn\u2019t load the workspace","\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u3081\u307e\u305b\u3093\u3067\u3057\u305f","Arbeitsbereich konnte nicht geladen werden"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
v=B.d(new D.e(x).j("Try again to load the team\u2019s latest work.","\u062d\u0627\u0648\u0644 \u0645\u062c\u062f\u062f\u064b\u0627 \u0644\u0639\u0631\u0636 \u0623\u062d\u062f\u062b \u0623\u0639\u0645\u0627\u0644 \u0627\u0644\u0641\u0631\u064a\u0642.","\u3082\u3046\u4e00\u5ea6\u8aad\u307f\u8fbc\u3093\u3067\u3001\u30c1\u30fc\u30e0\u306e\u6700\u65b0\u306e\u4f5c\u696d\u3092\u8868\u793a\u3057\u307e\u3059\u3002","Versuche es erneut, um die neuesten Arbeiten des Teams zu laden."),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s)
w=E.ns0(B.a([E.jw(B.d(new D.e(x).j("Retry","\u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u0645\u062d\u0627\u0648\u0644\u0629","\u518d\u8a66\u884c","Erneut versuchen"),s,s,s,s,s,s,s,s,s,s,s,s,s,s,s),s,!1,s,r.gdV())],y.p),v,Z.aiD,w)
r=w
break
case 0:r=new D.e(r.b.b).j("Loading workspace","\u062c\u0627\u0631\u064d \u062a\u062d\u0645\u064a\u0644 \u0645\u0633\u0627\u062d\u0629 \u0627\u0644\u0639\u0645\u0644","\u30ef\u30fc\u30af\u30b9\u30da\u30fc\u30b9\u3092\u8aad\u307f\u8fbc\u307f\u4e2d","Arbeitsbereich wird geladen")
u=J.kz(5,y.l)
for(t=0;t<5;++t)u[t]=G.b9e
r=B.J(s,s,s,E.FQ(B.h(u,C.h,s,C.b,C.j,12,C.c),!1,s,s,s,s),!1,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,r,s,s,!0,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s)
break
default:r=s}return r},
h(d){return new B.bx(new A.lZU(this),null,this.a.c,null)},
ciE(d){var x,w,v,u,t=this,s=null,r=t.a.c.as,q=B.a([],y.T)
for(x=0;x<4;++x){w=H.bJ[x]
v=new D.e(t.a.c.b.b)
u=w.a
q.push(new N.dU([v.j("Today","\u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5","Heute"),v.j("Tasks","\u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af","Aufgaben"),v.j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),v.j("Settings","\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a","\u8a2d\u5b9a","Einstellungen")][u],new B.c4(G.dPl[u],s,s,s,s,s,s,s,s,s,s,s,s,s),s,!0,s))}v=t.a.c.r
return AX.us(B.J(s,s,s,d,!0,s,s,s,s,s,!1,s,!1,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,s,C.o,s),new A.lYp(t),q,!1,s,s,s,new A.lYq(t),s,new A.lYr(t),v.a,r==null)}}
A.bRm.prototype={
p(){return new A.d8Z(new B.al(null,y.t))}}
A.d8Z.prototype={
gfw(){var x,w,v=this,u=v.d
if(u===$){x=v.a.c.oK()
w=O.uz(x,v.a.c,$.obt())
w.dl()
v.d!==$&&B.aK()
v.d=w
u=w}return u},
m(){this.gfw().m()
this.S()},
h(d){return new B.bx(new A.hJf(this),null,this.gfw().b,null)}}
A.cmG.prototype={
p(){var x=null,w=y.z
return new A.brG(new B.al(x,y.bs),new F.cC(M.bw,$.a4()),new B.al(x,w),new B.al(x,w),new B.al(x,w),new B.al(x,w))}}
A.cqX.prototype={
m(){var x=this,w=x.ak$
if(w!=null)w.a4(x.gd2())
x.ak$=null
x.S()},
bC(){this.bQ()
this.bR()
this.d3()}}
var z=a.updateTypes(["~(k0)","A(ha)","~()","bX<~>()","~(eT)","a5()","a2d(c)","a2f(c,cm)","~(ew)","kd<l>(c,C)","abD<~>(b(c))","QL(c)","a15(c,b?)","bx(c,e0)","abB(c,+comment,opensDay,position(+at,id,person,status,task,text(aX,l,l,dZ?,l,+(l,l,l,l)),A,j6))","aY3(c)","fg(c)","eC(c,C)","~(el)","~(ek)","hu(c,C)","hu(c)","b9(c,cC,~()?)","aU1(c)","Bz(c,bV,Z<V>)","hn(c,b?)","~(ef)","l(r,ff)","aXY(c)","b(x,Kb)","r(eW)","k3(c,eO)","~(en)","a2l(b)","n(c,dU,hL)","b(c,hH)","x(vL)","abw(c,b?)","a2k(dD)","kc<a8?>(c,b?)"])
A.ezw.prototype={
$3(d,e,f){return B.h(B.a([e,Ah.ar,f],y.p),C.k,null,C.b,C.f,0,C.c)},
$S:121}
A.ezt.prototype={
$2(d,e){return new B.bx(new A.ezr(this.a,e),null,e.b,null)},
$S:z+13}
A.ezr.prototype={
$2(d,e){return new E.a15(this.b,this.a.e,null)},
$S:z+12}
A.ezu.prototype={
$2(d,e){var x=null
return new B.n(Ag.a70,B.d(N.dQ(e,B.cY(d)),x,x,x,x,x,x,e,x,x,this.a.b.r.u(this.b.as),x,x,x,x,x),x)},
$S:97}
A.ezs.prototype={
$1(d){var x=null,w=this.b,v=w.c
return new B.u(x,48+v.b*v.c,B.Q(B.d(this.a.f,x,x,x,x,x,x,x,x,x,w.b.d.u(this.c.as),x,x,x,x,x),x,x),x)},
$S:68}
A.ezv.prototype={
$3(d,e,f){var x=null,w=B.d(e.a,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),v=e.r
v=v==null?x:new E.aY4(v,x)
return E.QK(e.w,!1,w,x,f,x,v)},
$S:z+24}
A.iFj.prototype={
$2(d,e){var x=null,w=this.a.a.c.c
w.toString
w=E.c5(w)
return B.d(e,x,x,x,x,x,x,x,x,x,(w==null?$.c1():w).b.r,C.a1,x,x,x,x)},
$S:59}
A.iFk.prototype={
$2(d,e){var x,w,v=this.a.a.c.a.c,u=v.b.b,t=e.a.a
u=D.aW(t[5],u)
x=t[2]
w=x==="maya"?K.cg:K.f0
x=v.cZ(x)
v=t[0]
return E.oe5(null,e.c,x,w,t[3],u,v)},
$S:z+14}
A.iFT.prototype={
$1(d){var x=this.a.a
return x.c.a.c.mo(x.d,d)},
$S:1}
A.iFU.prototype={
$3(d,e,f){var x=null,w="Write a comment",v="\u0627\u0643\u062a\u0628 \u062a\u0639\u0644\u064a\u0642\u064b\u0627",u="Kommentar schreiben",t=this.a.a.c,s=t.a.c.b.b
return F.D(B.a([F.R(E.a2i(x,!1,e,!0,x,x,x,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x,x,4,1,!1,x,x,new D.e(s).j(w,v,"\u30b3\u30e1\u30f3\u30c8\u3092\u66f8\u304f",u),x,x,x),1),t.Th(Ac.l_,new D.e(s).j("Send","\u0625\u0631\u0633\u0627\u0644","\u9001\u4fe1","Senden"),f)],y.p),C.cl,x,C.b,C.j,10,x,x)},
$S:z+22}
A.iKQ.prototype={
$2(d,e){var x=this.a,w=x.a,v=w.c.a.c.as
if(v==null||v.b.a!==w.d)return C.an
return new B.bx(new A.iKt(x,v),null,v,null)},
$S:12}
A.iKt.prototype={
$2(b3,b4){var x,w,v,u,t,s,r,q,p,o=null,n="Estimate (minutes)",m="\u0627\u0644\u062a\u0642\u062f\u064a\u0631 \u0628\u0627\u0644\u062f\u0642\u0627\u0626\u0642",l="Sch\xe4tzung (Minuten)",k="Priority",j="\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629",i="Priorit\xe4t",h="Erledigt",g="Reminder",f="Erinnerung",e=this.b,d=e.b,a0=this.a,a1=d.a,a2=a0.a.c.a.c.jF(a1),a3=a0.a.c.a.c.x===H.h8,a4=B.a2(b3,C.aa,y.w).w.a.a>=600,a5=e.c?e.jl(new D.e(a0.a.c.a.c.b.b)):C.dE,a6=a0.a.c.a.c,a7=a6.b.b,a8=E.aXU(C.aD,a0.giv(),B.d(new D.e(a7).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)),a9=a3&&!a4?a0.b67():o,b0=a6.x,b1=y.R,b2=y.p
b0=B.a([E.n8a(!0,a6.gV7(),o,B.a([new E.qS(H.y_,B.d(new D.e(a7).j("Details","\u0627\u0644\u062a\u0641\u0627\u0635\u064a\u0644","\u8a73\u7d30","Details"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),b1),new E.qS(H.h8,B.d(new D.e(a7).pL(a2.length),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),b1)],y.B),b0,y.aC)],b2)
if(a3){e=B.a([a0.ciC()],b2)
if(a4)e.push(a0.b67())
C.d.D(b0,e)}else{a6=a0.a.c.c
a6.toString
a6=E.c5(a6)
a1=B.d(a1,o,o,o,o,o,o,o,o,o,(a6==null?$.c1():a6).b.r,o,o,o,o,o)
a6=new D.e(a0.a.c.a.c.b.b).j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")
a7=a0.d
a7===$&&B.q()
a6=E.a2i(o,!1,a7,!0,o,a5.v(0,"title"),o,o,o,o,o,o,a6,o,1,o,!1,new A.iIz(a0,e),o,o,o,o,o)
a7=a0.a.c.a.c.b.b
b1=new D.e(a7).j("Notes","\u0627\u0644\u0645\u0644\u0627\u062d\u0638\u0627\u062a","\u30e1\u30e2","Notizen")
x=a0.e
x===$&&B.q()
b1=E.a2i(o,!1,x,!0,o,o,o,o,o,o,o,o,b1,o,8,3,!1,new A.iIA(a0,e),o,o,o,o,o)
a7=new D.e(a7).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
x=y.s
w=B.a([],x)
for(v=0;v<3;++v)w.push(H.bh[v].a)
u=a0.a.c.a.c
t=y.N
w=E.n81(u.gkX(),o,o,a7,new A.iIB(e,d),w,!0,d.d,t)
u=u.b.b
a7=new D.e(u).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
u=new D.e(u).j("Find a teammate","\u0627\u0628\u062d\u062b \u0639\u0646 \u0632\u0645\u064a\u0644","\u30e1\u30f3\u30d0\u30fc\u3092\u691c\u7d22","Teammitglied suchen")
x=B.a([],x)
for(v=0;v<5;++v)x.push(H.bS[v].a)
s=a0.a.c.a.c
t=E.FQ(B.h(B.a([a1,a6,b1,w,E.n81(s.gkU(),new D.e(s.b.b).j("No matching teammates","\u0644\u0627 \u064a\u0648\u062c\u062f \u0632\u0645\u0644\u0627\u0621 \u0645\u0637\u0627\u0628\u0642\u0648\u0646","\u4e00\u81f4\u3059\u308b\u30e1\u30f3\u30d0\u30fc\u306f\u3044\u307e\u305b\u3093","Keine passenden Teammitglieder"),u,a7,new A.iIC(e,d),x,!0,d.e,t)],b2),C.k,o,C.b,C.j,13,C.c),!1,o,o,o,o)
x=a0.a.c.a.c.b.b
a7=a5.v(0,"due")
u=new D.e(a0.a.c.a.c.b.b).j(n,m,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",l)
s=a5.v(0,"estimate")
w=C.q.G(d.r,5,480)
b1=a0.a.c.a.c.b.b
a6=new D.e(b1).j(n,m,"\u898b\u7a4d\u3082\u308a\uff08\u5206\uff09",l)
u=E.n82(E.ns1(new D.e(b1).j("Decrease","\u062a\u0642\u0644\u064a\u0644","\u6e1b\u3089\u3059","Verringern"),new D.e(b1).j("Increase","\u0632\u064a\u0627\u062f\u0629","\u5897\u3084\u3059","Erh\xf6hen"),480,5,new A.iID(e,d),a6,5,w),s,o,u)
s=B.d(new D.e(b1).j(k,j,"\u512a\u5148\u5ea6",i),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
b1=new D.e(b1).j(k,j,"\u512a\u5148\u5ea6",i)
w=B.a([],y._)
for(a1=y.M,v=0;v<3;++v){r=L.j5[v]
a6=new D.e(a0.a.c.a.c.b.b)
w.push(new E.qS(r,new B.N([a6.j("Low","\u0645\u0646\u062e\u0641\u0636\u0629","\u4f4e","Niedrig"),a6.j("Normal","\u0639\u0627\u062f\u064a\u0629","\u4e2d","Normal"),a6.j("High","\u0639\u0627\u0644\u064a\u0629","\u9ad8","Hoch")][r.a],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),a1))}a1=E.eBe(!0,new A.iIE(e,d),w,b1,d.w,y.aw)
a6=B.d(new D.e(a0.a.c.a.c.b.b).j("Labels","\u0627\u0644\u0648\u0633\u0648\u0645","\u30e9\u30d9\u30eb","Labels"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o)
b1=B.a([],b2)
for(w=d.x.a,v=0;v<3;++v){q=H.hR[v]
p=new D.e(a0.a.c.a.c.b.b)
b1.push(new E.abx(new B.N([p.j("Planning","\u062a\u062e\u0637\u064a\u0637","\u4f01\u753b","Planung"),p.j("Review","\u0645\u0631\u0627\u062c\u0639\u0629","\u30ec\u30d3\u30e5\u30fc","Pr\xfcfung"),p.j("Fieldwork","\u0639\u0645\u0644 \u0645\u064a\u062f\u0627\u0646\u064a","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af","Feldarbeit")][q.a],o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),w.k(0,q),new A.iIF(e,q),o,o,o))}a1=E.FQ(B.h(B.a([new A.duf(e,new D.e(x),a7,o),u,new E.N_(s,!0,o,o),a1,new E.N_(a6,!0,o,o),A6.hX(b1,M.av,C.w,8,8)],b2),C.k,o,C.b,C.j,10,C.c),!1,o,o,o,o)
a6=a0.a.c.a.c.b.b
a7=d.z
a6=B.a([E.HU(!1,o,o,o,!1,o,o,o,B.d(new D.e(a6).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",h),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),E.cti(new A.iIG(e,d),new D.e(a6).j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86",h),!1,d.y)),E.HU(!1,o,o,o,!1,o,o,o,B.d(new D.e(a6).j(g,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",f),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),E.ns5(new A.iII(e,d),new D.e(a6).j(g,"\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc",f),a7))],b2)
if(a7)a6.push(new B.n(A3.f5,new A.ckr(new D.e(a0.a.c.a.c.b.b).j("Reminder time","\u0648\u0642\u062a \u0627\u0644\u062a\u0630\u0643\u064a\u0631","\u30ea\u30de\u30a4\u30f3\u30c0\u30fc\u306e\u6642\u523b","Erinnerungszeit"),d.Q,new A.iIJ(e,d),o),o))
a6=E.X_(a6,o,o,o)
e=e.ghY()?a0.a.c.gUQ():o
C.d.D(b0,B.a([t,a1,a6,B.h(B.a([new B.a7(C.aK,o,o,E.HT(!1,B.d(new D.e(a0.a.c.a.c.b.b).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),o,o,o,o,o,o,o,o,o,o,o,o,o,o,o),o,o,e),o),G.fcQ],b2),C.k,o,C.b,C.j,0,C.c)],b2))}return F.pM(!1,A.aY7(B.h(b0,C.k,o,C.b,C.j,14,C.c),a9,!0,a8),new A.iIK(a0),y.cM)},
$S:z+39}
A.iIK.prototype={
$2(d,e){if(!d)this.a.cf()},
$S:86}
A.iIz.prototype={
$1(d){return this.b.oX(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iIA.prototype={
$1(d){return this.b.oT(d,this.a.a.c.a.c.b.b)},
$S:1}
A.iIB.prototype={
$1(d){var x=this.a
x.b=this.b.oH(d)
x.W()
return null},
$S:1}
A.iIC.prototype={
$1(d){var x=this.a
x.b=this.b.oC(d)
x.W()
return null},
$S:1}
A.iID.prototype={
$1(d){var x=this.a
x.b=this.b.oD(d)
x.W()
return null},
$S:2}
A.iIE.prototype={
$1(d){var x=this.a
x.b=this.b.oG(d)
x.W()
return null},
$S:z+32}
A.iIF.prototype={
$1(d){return this.a.na(this.b)},
$S:3}
A.iIG.prototype={
$1(d){var x=this.a
x.b=this.b.n3(d===!0)
x.W()
return null},
$S:23}
A.iII.prototype={
$1(d){var x=this.a
x.b=this.b.ni(d)
x.W()
return null},
$S:3}
A.iIJ.prototype={
$1(d){var x=this.a
x.b=this.b.oI(d)
x.W()
return null},
$S:2}
A.lAO.prototype={
$1(d){return this.a.e.$1(d.a*60+d.b)},
$S:z+8}
A.kgo.prototype={
$1(d){var x=null,w=this.a
return B.d(w.toUpperCase(),x,x,3,x,x,x,w,x,x,x,x,x,x,x,x)},
$S:37}
A.kgG.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d))},
$S:4}
A.jg7.prototype={
$1(d){var x=this.a.e.gbd()
return x==null?null:x.iS()},
$S:96}
A.jg6.prototype={
$1(d){return A.nlq(new A.jg5(this.a))},
$S:103}
A.jg5.prototype={
$1(d){var x=this.a
return new B.bx(new A.jg4(x),null,x.a.c,null)},
$S:139}
A.jg4.prototype={
$2(d,e){return A.ow_(this.a,d)},
$S:12}
A.jfJ.prototype={
$2(d,e){var x=e.b>=840,w=this.a,v=w.a.c.as
v=v==null?null:v.b.a
return Q.vY(new A.jfE(w,x),new A.jfF(),new A.jfG(w),new A.jfH(w,x),458,new A.jfI(w),v,null,y.N)},
$S:z+9}
A.jfI.prototype={
$1(d){if(d==null)this.a.a.c.fg(null)},
$S:63}
A.jfH.prototype={
$1(d){var x=this.a
return x.gfh().rF(A.ovY(x),this.b)},
$S:7}
A.jfF.prototype={
$1(d){return E.n86(d,null,y.H)},
$S:z+10}
A.jfE.prototype={
$2(d,e){var x=this.a
return x.gfh().rt(new I.a5(new A.jfD(x,e),null),this.b)},
$S:85}
A.jfD.prototype={
$2(d,e){if(e.b<96)return C.an
return new A.cjw(this.a,this.b,null)},
$S:10}
A.jfG.prototype={
$1(d){var x,w=null,v=this.a,u=v.a.c,t=E.aXU(C.aD,w,B.d(new D.e(u.b.b).j("Task details","\u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u8a73\u7d30","Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w))
u=u.y===L.eq&&u.gjo().length!==0
v=v.a.c.b.b
x=B.d(new D.e(v).j("Choose a task","\u0627\u062e\u062a\u0631 \u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u3092\u9078\u3093\u3067\u304f\u3060\u3055\u3044","W\xe4hle eine Aufgabe"),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w)
return A.aY7(A.oHf(AO.oY(E.bue(w,B.d(new D.e(v).j("Open a row to see the details and edit it here.","\u0627\u0641\u062a\u062d \u0635\u0641\u064b\u0627 \u0644\u0639\u0631\u0636 \u062a\u0641\u0627\u0635\u064a\u0644 \u0627\u0644\u0645\u0647\u0645\u0629 \u0648\u062a\u0639\u062f\u064a\u0644\u0647\u0627 \u0647\u0646\u0627.","\u884c\u3092\u958b\u304f\u3068\u3001\u3053\u3053\u306b\u8a73\u7d30\u304c\u8868\u793a\u3055\u308c\u3001\u7de8\u96c6\u3067\u304d\u307e\u3059\u3002","\xd6ffne eine Zeile, um die Details hier zu sehen und zu bearbeiten."),w,w,w,w,w,w,w,w,w,w,w,w,w,w,w),x),!1,!1,!1,u)),w,!1,t)},
$S:z+11}
A.jft.prototype={
$1(d){var x=this.a.a.c
new A.jfs(d).$1(x.c)
x.W()
return null},
$S:1}
A.jfs.prototype={
$1(d){return d.c=this.a},
$S:z+0}
A.jfu.prototype={
$0(){return this.a.a.c.p_()},
$S:0}
A.jfv.prototype={
$0(){var x=this.a.a.c
new A.jfr().$1(x.c)
x.W()
return null},
$S:0}
A.jfr.prototype={
$1(d){return d.a=L.fn},
$S:z+0}
A.jfw.prototype={
$0(){var x=this.a.a.c
new A.jfq(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.jfq.prototype={
$1(d){var x=B.aS(d.d,y.N)
x.az(0,this.a)
return d.d=x},
$S:z+0}
A.jfx.prototype={
$0(){var x=this.a.a.c
new A.jfp(this.b).$1(x.c)
x.W()
return null},
$S:0}
A.jfp.prototype={
$1(d){var x=B.aS(d.e,y.N)
x.az(0,this.a)
return d.e=x},
$S:z+0}
A.jfy.prototype={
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
if(q){q=A.ow2(p)
q=E.jw(B.d(new D.e(w.b.b).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),r,!1,r,q)}else q=r
x=E.bue(q,u,x)
q=x}else{x=s.c
p=B.d(new D.e(x.a.c.b.b).oo(p),r,r,r,r,r,r,r,r,r,r,r,r,r,r,r)
w=B.a([],y.p)
for(u=q.length,t=0;t<q.length;q.length===u||(0,B.H)(q),++t)w.push(A.ow0(x,q[t]))
q=E.X_(w,p,r,r)}return q},
$S:290}
A.jfL.prototype={
$1(d){return this.a.a.c.mC(this.b.a)},
$S:23}
A.jfM.prototype={
$0(){var x=this.a,w=x.a.c,v=this.b
return w.e?w.mC(v.a):x.du(v)},
$S:0}
A.jfz.prototype={
$2(d,e){var x=this.a.a.c.b.b,w=new D.e(x).j("Task actions","\u0625\u062c\u0631\u0627\u0621\u0627\u062a \u0627\u0644\u0645\u0647\u0645\u0629","\u30bf\u30b9\u30af\u306e\u64cd\u4f5c","Aufgabenaktionen")
x=x===H.ao?"\u060c ":" \xb7 "
return E.Ka(G.dCL,e.e,null,w+x+this.b.gcN(0),null)},
$S:z+7}
A.jfk.prototype={
$1(d){return this.a.k(0,d.a)},
$S:z+1}
A.jfl.prototype={
$1(d){return d.y},
$S:z+1}
A.jfm.prototype={
$0(){var x=this.a,w=this.b
return A.c4K(x,w,new A.jfj(x,w,this.c))},
$S:0}
A.jfj.prototype={
$0(){return this.a.a.c.iO(this.b,!this.c)},
$S:0}
A.jfn.prototype={
$0(){return A.dFI(this.a,this.b)},
$S:0}
A.jfo.prototype={
$0(){var x=this.a,w=this.b
return A.c4K(x,w,new A.jfi(x,w))},
$S:0}
A.jfi.prototype={
$0(){var x=this.a,w=x.a.c.oL(this.b),v=x.gfh(),u=x.c
u.toString
v=$.aE.CW$.x.v(0,v.b)
if(v==null)v=u
u=x.a.c.b.b
E.n0s(v,new D.e(u).j("Tasks deleted","\u062d\u064f\u0630\u0641\u062a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u524a\u9664\u3057\u307e\u3057\u305f","Aufgaben gel\xf6scht"),new D.e(u).j("Undo","\u062a\u0631\u0627\u062c\u0639","\u5143\u306b\u623b\u3059","R\xfcckg\xe4ngig"),new A.jfh(x,w))},
$S:0}
A.jfh.prototype={
$0(){var x=this.a.a.c,w=x.a
w.oV(this.b)
x.z=w.giU()
x.W()
return null},
$S:0}
A.jfB.prototype={
$1(d){var x,w,v,u=null,t=B.a([],y.p)
for(x=this.a,w=0;w<3;++w){v=H.bh[w]
t.push(new E.a2g(new B.N(D.aW(v.b,x.a.c.b.b),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),u,u,u,new A.jfA(d,v),!1,u,!1,u,u))}return E.X_(t,u,u,u)},
$S:z+15}
A.jfA.prototype={
$0(){B.aB(this.a,!1).aR(this.b.a)
return null},
$S:0}
A.jfC.prototype={
$0(){return this.a.a.c.oA(this.b,this.c)},
$S:0}
A.jg2.prototype={
$0(){return A.nNd(this.a)},
$S:0}
A.jfK.prototype={
$1(d){return d.lm()},
$S:z+0}
A.jg3.prototype={
$0(){return A.jfN(this.a)},
$S:9}
A.jg1.prototype={
$1(d){return new AE.fg(new A.jfY(this.a,this.b),null)},
$S:z+16}
A.jfY.prototype={
$2(d,e){return B.h(B.a([new I.a5(new A.jfW(this.a,this.b,e),null)],y.p),C.k,null,C.b,C.j,12,C.c)},
$S:125}
A.jfW.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=null
if(B.a2(d,C.aa,y.w).w.a.a>=600){x=B.S(d,C.z)
x=x==null?j:x.gR()
w=e.b/(x==null?C.x:x).a_(1)>=350}else w=!1
v=e.b
if(w)v=(v-16)/2
x=this.b
u=new D.e(x.a.c.b.b).j("Status","\u0627\u0644\u062d\u0627\u0644\u0629","\u30b9\u30c6\u30fc\u30bf\u30b9","Status")
t=this.a
s=t.a
r=B.a([],y.j)
for(q=y.J,p=0;p<3;++p){o=L.iX[p]
n=new D.e(x.a.c.b.b)
r.push(new E.qo(o,new B.N([n.j("All","\u0627\u0644\u0643\u0644","\u3059\u3079\u3066","Alle"),n.j("Open","\u0645\u0641\u062a\u0648\u062d\u0629","\u672a\u5b8c\u4e86","Offen"),n.j("Done","\u0645\u0643\u062a\u0645\u0644\u0629","\u5b8c\u4e86","Erledigt")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),q))}q=this.c
s=E.aY9(r,u,new A.jfS(t,q),s,y.b3)
u=new D.e(x.a.c.b.b).j("Sort by","\u062a\u0631\u062a\u064a\u0628 \u062d\u0633\u0628","\u4e26\u3079\u66ff\u3048","Sortieren nach")
r=t.b
n=B.a([],y.d)
for(m=y.u,p=0;p<3;++p){o=L.j0[p]
l=new D.e(x.a.c.b.b)
n.push(new E.qo(o,new B.N([l.j("Due date","\u062a\u0627\u0631\u064a\u062e \u0627\u0644\u0627\u0633\u062a\u062d\u0642\u0627\u0642","\u671f\u9650","F\xe4lligkeitsdatum"),l.j("Priority","\u0627\u0644\u0623\u0648\u0644\u0648\u064a\u0629","\u512a\u5148\u5ea6","Priorit\xe4t"),l.j("Title","\u0627\u0644\u0639\u0646\u0648\u0627\u0646","\u30bf\u30a4\u30c8\u30eb","Titel")][o.a],j,j,j,j,j,j,j,j,j,j,j,j,j,j,j,j),m))}u=E.aY9(n,u,new A.jfT(t,q),r,y.cL)
r=new D.e(x.a.c.b.b).j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
n=y.s
m=B.a([],n)
for(p=0;p<3;++p)m.push(H.bh[p].a)
l=x.a.c
k=y.N
m=E.n80(j,j,l.gkX(),r,new A.jfU(t,q),m,j,t.c,k)
l=new D.e(l.b.b).j("Assignee","\u0627\u0644\u0645\u0643\u0644\u0651\u0641","\u62c5\u5f53\u8005","Zust\xe4ndig")
n=B.a([],n)
for(p=0;p<5;++p)n.push(H.bS[p].a)
return F.bd(M.L,B.a([new B.u(v,j,s,j),new B.u(v,j,u,j),new B.u(v,j,m,j),new B.u(v,j,E.n80(j,j,x.a.c.gkU(),l,new A.jfV(t,q),n,j,t.d,k),j)],y.p),M.av,C.w,M.L,16,16,j)},
$S:z+17}
A.jfS.prototype={
$1(d){return this.b.$1(new A.jfR(this.a,d))},
$S:z+18}
A.jfR.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.jfT.prototype={
$1(d){return this.b.$1(new A.jfQ(this.a,d))},
$S:z+19}
A.jfQ.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.jfU.prototype={
$1(d){return this.b.$1(new A.jfP(this.a,d))},
$S:17}
A.jfP.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.jfV.prototype={
$1(d){return this.b.$1(new A.jfO(this.a,d))},
$S:17}
A.jfO.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.jg0.prototype={
$1(d){var x=null,w=this.b,v=w.a.c.b.b
return B.a([E.eze(B.d(new D.e(v).j("Clear filters","\u0645\u0633\u062d \u0627\u0644\u062a\u0635\u0641\u064a\u0629","\u7d5e\u308a\u8fbc\u307f\u3092\u89e3\u9664","Filter zur\xfccksetzen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.jfZ(w,d)),E.HT(!1,B.d(new D.e(v).j("Apply","\u062a\u0637\u0628\u064a\u0642","\u9069\u7528","Anwenden"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.jg_(this.a,w,d))],y.p)},
$S:187}
A.jfZ.prototype={
$0(){A.nNd(this.a)
this.b.$0()},
$S:0}
A.jg_.prototype={
$0(){var x=this.b.a.c
new A.jfX(this.a).$1(x.c)
x.W()
this.c.$0()},
$S:0}
A.jfX.prototype={
$1(d){var x=this.a
d.a=x.a
d.d=x.c
d.e=x.d
d.b=x.b},
$S:z+0}
A.m4E.prototype={
$2(d,e){var x=null
return F.a3(new B.t(new B.C(0,1/0,e.d,1/0),B.Q(this.a,x,x),x),C.m,x,C.u,x,x,x,x,x,x,!1,C.y)},
$S:z+20}
A.mcN.prototype={
$1(d){return this.a.aR(d)},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcO.prototype={
$1(d){var x,w,v,u=this,t=null,s=u.a,r=s==null?t:s.$1(new A.mcf(d,u.e))
if(r==null)r=C.aD
s=B.d(u.b,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t)
x=u.c.$1(d)
w=B.a([],y.p)
v=J.cw(r)
if(v.gag(r)>1)C.d.D(w,v.qh(r,v.gag(r)-1))
w.push(E.jw(B.d(u.d,t,t,t,t,t,t,t,t,t,t,t,t,t,t,t),t,!1,t,new A.mcg(d)))
if(v.gf8(r))w.push(v.gb6(r))
return F.a3(E.ezS(w,x,s),C.m,t,C.u,t,t,t,t,t,t,!1,C.y)},
$S:z+21}
A.mcf.prototype={
$1(d){B.aB(this.a,!1).aR(d)
return null},
$0(){return this.$1(null)},
$S(){return this.b.l("~([0?])")}}
A.mcg.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.lBS.prototype={
$0(){return new I.a5(new A.lBR(this.a,this.b),null)},
$S:z+5}
A.lBR.prototype={
$2(d,e){var x,w,v,u,t,s,r=null,q=e.b,p=q>=740,o=this.a,n=o.a.c,m=new D.e(n.b.b).j("Time","\u0627\u0644\u0648\u0642\u062a","\u4f5c\u696d\u6642\u9593","Zeiterfassung"),l=this.b,k=B.a([],y.W)
for(x=y.i,w=0;w<2;++w){v=Ak.eL[w]
u=new D.e(o.a.c.b.b)
k.push(new E.qS(v,new B.N([u.j("Timesheet","\u0633\u062c\u0644 \u0627\u0644\u0633\u0627\u0639\u0627\u062a","\u30bf\u30a4\u30e0\u30b7\u30fc\u30c8","Stundenzettel"),u.j("Report","\u0627\u0644\u062a\u0642\u0631\u064a\u0631","\u30ec\u30dd\u30fc\u30c8","Bericht")][v.a],r,r,r,r,r,r,r,r,r,r,r,r,r,r,r,r),x))}t=E.n8a(!p,n.gV8(),m,k,l,y.aG)
n=y.p
m=B.a([],n)
if(p)m.push(F.D(B.a([t,new B.u(300,r,A.nRD(o),r)],n),C.h,r,C.cU,C.j,0,r,r))
else C.d.D(m,B.a([t,A.nRD(o)],n))
switch(l.a){case 0:q=A.oCN(o)
o=A.oCM(o,p)
q=p?F.D(B.a([F.R(q,5),F.R(o,6)],n),C.v,r,C.b,C.j,20,r,r):B.h(B.a([q,o],n),C.k,r,C.b,C.j,16,C.c)
break
case 1:q=p?(q-20)/2:r
s=A.oy_(o)
if(q==null){q=B.a([new X.hI(A.nPt(o),150,12,r),A.nP7(o)],n)
if(s!=null)q.push(s)
q.push(A.nOP(o,220))}else{l=B.aL(A.nPt(o),y.l)
if(s!=null)l.push(s)
q=B.a([new X.hI(l,150,12,r),new X.hI(B.a([A.nP7(o),A.nOP(o,Math.max(220,q*7/12-52))],n),300,20,r)],n)}q=B.h(q,C.k,r,C.b,C.j,16,C.c)
break
default:q=r}m.push(q)
return B.h(m,C.k,r,C.b,C.j,16,C.c)},
$S:16}
A.lBt.prototype={
$3(d,e,f){var x=this.a
return F.e9(x.Th(d,e,new A.lBu(x,f)),C.eG)},
$S:1153}
A.lBu.prototype={
$0(){return this.a.a.c.jV(this.b)},
$S:0}
A.lBs.prototype={
$1(d){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:4}
A.lBr.prototype={
$1(d){var x=this.a.a.c
x.cx.a2(0,this.b,d)
x.W()
return null},
$S:113}
A.lBq.prototype={
$1(d){return d.a[0].i(0,this.a)},
$S:92}
A.lBz.prototype={
$0(){return A.lBv(this.a)},
$S:9}
A.lBy.prototype={
$1(d){return new A.aU1(this.a.a.c,this.b)},
$S:z+23}
A.lBx.prototype={
$1(d){var x=null
return B.a([E.HT(!1,B.d(new D.e(this.a.a.c.b.b).j("Add entry","\u0625\u0636\u0627\u0641\u0629 \u062a\u0633\u062c\u064a\u0644","\u8a18\u9332\u3092\u8ffd\u52a0","Eintrag hinzuf\xfcgen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.lBw(this.b,d))],y.p)},
$S:192}
A.lBw.prototype={
$0(){var x=this.a.gbd()
x=x==null?null:x.a.c.oy(x.gc3())
if(x===!0)this.b.$1(!0)},
$S:0}
A.lBJ.prototype={
$0(){var x=0,w=B.ar(y.H),v=this,u,t
var $async$$0=B.as(function(d,e){if(d===1)return B.ao(e,w)
for(;;)switch(x){case 0:u=v.a
t=u.c
t.toString
x=2
return B.ae(E.n0n(new A.lBI(u),t,y.y),$async$$0)
case 2:if(e===!0&&u.c!=null){u=u.a.c
u.f=!1
u.fc(H.bj)}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lBI.prototype={
$1(d){var x=null,w="Sign out",v="\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c",u="Abmelden",t=this.a.a.c.b.b,s=B.d(new D.e(t).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),r=B.d(new D.e(t).j("Sign out of Fieldwork Studio?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u0645\u0646 \u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643\u061f","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa\u304b\u3089\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3059\u304b\uff1f","Von Fieldwork Studio abmelden?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.ezS(B.a([E.jw(B.d(new D.e(t).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!1,x,new A.lBA(d)),E.jw(B.d(new D.e(t).j(w,v,"\u30ed\u30b0\u30a2\u30a6\u30c8",u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.lBB(d))],y.p),r,s)},
$S:z+6}
A.lBA.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.lBB.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.lBK.prototype={
$1(d){var x=this.a
new A.lBH(x,d).$0()
x.W()
return null},
$S:z+4}
A.lBH.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lBL.prototype={
$1(d){var x=this.a
new A.lBG(x,d).$0()
x.W()
return null},
$S:z+4}
A.lBG.prototype={
$0(){return this.a.a=this.b},
$S:0}
A.lBM.prototype={
$1(d){var x=this.a
new A.lBF(x,d).$0()
x.W()
return null},
$S:8}
A.lBF.prototype={
$0(){var x=this.b
if(x===0)x=null
return this.a.d=x},
$S:0}
A.lBN.prototype={
$1(d){var x=this.a
new A.lBE(x,d).$0()
x.W()
return null},
$S:z+26}
A.lBE.prototype={
$0(){return this.a.b=this.b},
$S:0}
A.lBO.prototype={
$1(d){var x=this.a
new A.lBD(x,d).$0()
x.W()
return null},
$S:3}
A.lBD.prototype={
$0(){return this.a.c=this.b},
$S:0}
A.lBP.prototype={
$2(d,e){return new D.e(this.a.a.c.b.b).aY(C.i.a3(d*60))},
$S:z+27}
A.lBQ.prototype={
$1(d){var x=this.a
new A.lBC(x,d).$0()
x.W()
return null},
$S:8}
A.lBC.prototype={
$0(){return this.a.e=C.i.a3(this.b*60)},
$S:0}
A.iOT.prototype={
$2(d,e){var x,w,v,u=null,t=this.a,s=t.a.c.b.b,r=new D.e(s),q=t.gc3(),p=q.f?q.jl(r):C.dE,o=r.j("Starts","\u064a\u0628\u062f\u0623","\u958b\u59cb","Beginn"),n=q.r?u:D.qN(q.a,q.b),m=B.U(2020,1,1,0,0,0,0),l=B.U(2040,12,31,0,0,0,0)
n=E.nrQ($.dp(),p.v(0,"start"),m,u,o,l,q.gpE(),n)
l=p.v(0,"end")
l=E.n82(new A.ckr(r.j("Ends","\u064a\u0646\u062a\u0647\u064a","\u7d42\u4e86","Ende"),q.c,new A.iOD(t),u),l,u,u)
o=r.j("Project","\u0627\u0644\u0645\u0634\u0631\u0648\u0639","\u30d7\u30ed\u30b8\u30a7\u30af\u30c8","Projekt")
q=q.d
m=B.a([],y.P)
for(x=y.E,w=0;w<3;++w){v=H.bh[w]
m.push(new E.qo(v.a,new B.N(D.aW(v.b,s),u,u,u,u,u,u,u,u,u,u,u,u,u,u,u,u),x))}s=E.aY9(m,o,new A.iOE(t),q,y.N)
q=r.j("Work note","\u0645\u0644\u0627\u062d\u0638\u0629 \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30e1\u30e2","Arbeitsnotiz")
o=r.j("What did you work on?","\u0639\u0644\u0649 \u0645\u0627\u0630\u0627 \u0639\u0645\u0644\u062a\u061f","\u3069\u3093\u306a\u4f5c\u696d\u3092\u3057\u307e\u3057\u305f\u304b\uff1f","Woran hast du gearbeitet?")
return B.h(B.a([n,l,s,E.a2i(u,!1,u,!0,u,p.v(0,"note"),u,u,u,o,u,u,q,u,5,2,!1,new A.iOF(t),u,u,u,u,u)],y.p),C.k,u,C.b,C.j,12,C.c)},
$S:88}
A.iOD.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iO4(x,d).$0()
w.W()
return null},
$S:2}
A.iO4.prototype={
$0(){return this.a.gc3().c=this.b},
$S:0}
A.iOE.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iO3(x,d).$0()
w.W()
return null},
$S:1}
A.iO3.prototype={
$0(){return this.a.gc3().d=this.b},
$S:0}
A.iOF.prototype={
$1(d){var x=this.a,w=x.gc3()
new A.iO2(x,d).$0()
w.W()
return null},
$S:1}
A.iO2.prototype={
$0(){return this.a.gc3().e=this.b},
$S:0}
A.lOP.prototype={
$0(){return new I.a5(new A.lNQ(this.a),null)},
$S:z+5}
A.lNQ.prototype={
$2(a7,a8){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=null,a6=B.S(a7,C.z)
a6=a6==null?a5:a6.gR()
a6=(a6==null?C.x:a6).a_(1)
x=$.dp()
w=B.U(B.an(x),B.aw(x),B.aG(x)+(1-B.b5(x)),0,0,0,0)
x=this.a
v=new I.cp(A.oEo(x),x.w)
u=x.a.c
t=new I.cp(new A.epm(new D.e(u.b.b),u.gj7().length,x.a.c.jc(w),x.a.c.hp(w),a5),x.y)
s=x.a.c.gnR()
u=B.d(new D.e(x.a.c.b.b).j("Today\u2019s plan","\u062e\u0637\u0629 \u0627\u0644\u064a\u0648\u0645","\u4eca\u65e5\u306e\u4e88\u5b9a","Plan f\xfcr heute"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
r=y.p
q=B.a([],r)
if(s.length===0)q.push(E.HU(!1,a5,a5,a5,!1,a5,a5,a5,B.d(new D.e(x.a.c.b.b).j("No tasks due today.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0633\u062a\u062d\u0642\u0629 \u0627\u0644\u064a\u0648\u0645.","\u4eca\u65e5\u304c\u671f\u9650\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Heute ist nichts f\xe4llig."),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),a5))
for(p=s.length,o=0;n=s.length,o<n;s.length===p||(0,B.H)(s),++o)q.push(A.oDL(x,s[o]))
p=x.a.c.b.b
m=B.d(new D.e(p).j("View all tasks","\u0639\u0631\u0636 \u0643\u0644 \u0627\u0644\u0645\u0647\u0627\u0645","\u3059\u3079\u3066\u306e\u30bf\u30b9\u30af\u3092\u8868\u793a","Alle Aufgaben anzeigen"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
p=n===0?a5:new D.e(p).o1(new B.aV(s,new A.lNt(),B.aN(s).l("aV<1>")).gag(0),s.length)
p=p==null?a5:B.d(p,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q.push(E.HU(!1,Az.ahl,AA.TO,new A.lNu(x),!1,a5,G.euD,p,m,a5))
l=new I.cp(E.X_(q,u,Ay.il,a5),x.x)
u=x.a.c.b.b
q=new D.e(u).j("Time blocks","\u0641\u062a\u0631\u0627\u062a \u0627\u0644\u0639\u0645\u0644","\u4f5c\u696d\u30d6\u30ed\u30c3\u30af","Zeitbl\xf6cke")
u=new D.e(u).j("No time logged today yet.","\u0644\u0645 \u064a\u064f\u0633\u062c\u064e\u0651\u0644 \u0648\u0642\u062a \u0627\u0644\u064a\u0648\u0645 \u0628\u0639\u062f.","\u4eca\u65e5\u306e\u8a18\u9332\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Heute noch keine Zeit erfasst.")
m=B.a([],y.f)
for(p=x.a.c.go2(),n=p.length,o=0;o<p.length;p.length===n||(0,B.H)(p),++o){k=p[o]
j=x.a.c
i=j.b.b
h=k.a
m.push(new E.Kb(new B.N(D.aW(h[3],i),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(j.c7(h[4]),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(new D.e(x.a.c.b.b).nQ(k),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)))}g=A.nRY(x,"blocks",q,u,m)
u=B.d(new D.e(x.a.c.b.b).j("Later this week","\u0644\u0627\u062d\u0642\u064b\u0627 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u6b8b\u308a","Sp\xe4ter diese Woche"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q=B.a([],r)
for(p=x.a.c.gmO(),n=p.length,m=y.w,j=y.O,o=0;o<p.length;p.length===n||(0,B.H)(p),++o){f=p[o]
i=D.aW(f.b,x.a.c.b.b)
h=B.a2(a7,C.z,m)
h=h==null?a5:h.w
h=h==null?a5:h.gR()
h=(h==null?C.x:h).a_(1)
e=x.a
d=f.d
if(h>=1.6){h=e.c.c7(d)
e=x.a.c.b.b
d=e===H.ao?"\u060c ":" \xb7 "
e=h+d+new D.e(e).gcs()[B.b5(f.f)-1]
h=e}else h=e.c.c7(d)
e=B.a2(a7,C.z,m)
e=e==null?a5:e.w
e=e==null?a5:e.gR()
e=(e==null?C.x:e).a_(1)>=1.6?a5:new B.N(new D.e(x.a.c.b.b).gcs()[B.b5(f.f)-1],a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q.push(new E.a2g(new B.N(i,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(h,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.c4(AC.qb,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,new I.ay("today-later-lead-"+f.a,j)),e,new A.lNv(x,f),!1,a5,!1,a5,a5))}if(x.a.c.gmO().length===0)q.push(E.HU(!1,a5,a5,a5,!1,a5,a5,a5,B.d(new D.e(x.a.c.b.b).j("There are no open tasks coming up.","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0641\u062a\u0648\u062d\u0629 \u0642\u0627\u062f\u0645\u0629.","\u4e88\u5b9a\u3055\u308c\u3066\u3044\u308b\u672a\u5b8c\u4e86\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093\u3002","Es stehen keine offenen Aufgaben an."),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),a5))
a0=E.X_(q,u,a5,a5)
u=B.d(new D.e(x.a.c.b.b).j("Team activity","\u0646\u0634\u0627\u0637 \u0627\u0644\u0641\u0631\u064a\u0642","\u30c1\u30fc\u30e0\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Teamaktivit\xe4t"),a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)
q=B.a([],r)
for(p=y.F,o=0;o<5;++o){a1=H.bS[o]
n=x.a.c
a2=D.aW(a1.b,n.b.b)
m=a1.a
f=n.jk(m)
m=Aj.i8(new E.WW(a2,32,a5,new I.ay("today-team-lead-"+m,j)),1.15,0)
n=x.c.q(p)
n=n==null?a5:n.w.c
if(n==null)n=$.c1()
i=x.a
if(f==null)i=new D.e(i.c.b.b).j("Not tracking a task","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0645\u0629 \u0642\u064a\u062f \u0627\u0644\u062a\u0648\u0642\u064a\u062a","\u8a08\u6e2c\u4e2d\u306e\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine Aufgabe in Erfassung")
else{i=i.c.b.b
i=D.aW(f.b,i)}h=x.c.q(p)
h=h==null?a5:h.w.c
if(h==null)h=$.c1()
q.push(new B.n(G.cof,new F.b9(C.w,C.b,C.j,C.h,a5,C.c,a5,8,B.a([new B.a6(!0,m,a5),new F.br(1,C.a9,B.h(B.a([new B.N(a2,a5,n.b.f,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5),new B.N(i,a5,h.b.e,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5)],r),C.v,a5,C.b,C.j,2,C.c),a5)],r),a5),a5))}a3=E.X_(q,u,a5,a5)
u=x.a.c.jv(H.iS)
a4=O.ll(new A.lNw(x),x.a.c.a.e.$0(),u,y.k)
u=new A.lO_()
q=x.a.c.b.b
p=$.dp()
n=new D.e(q).gcs()[B.b5(p)-1]
m=q===H.ao?"\u060c ":" \xb7 "
p=new D.e(q).hK(p)
q=x.c
q.toString
q=E.c5(q)
if(q==null)q=$.c1()
q=B.d(n+m+p,a5,a5,a5,a5,a5,a5,a5,a5,a5,q.b.r,a5,a5,a5,a5,a5)
p=new D.e(x.a.c.b.b).j("Good morning, Maya","\u0635\u0628\u0627\u062d \u0627\u0644\u062e\u064a\u0631 \u064a\u0627 \u0645\u0627\u064a\u0627","\u304a\u306f\u3088\u3046\u3054\u3056\u3044\u307e\u3059\u3001\u30de\u30e4\u3055\u3093","Guten Morgen, Maya")
x=x.c
x.toString
x=E.c5(x)
x=B.a([B.h(B.a([q,B.J(a5,a5,a5,B.d(p,a5,a5,a5,a5,a5,a5,a5,a5,a5,(x==null?$.c1():x).b.b,a5,a5,a5,a5,a5),!1,a5,a5,a5,a5,a5,!1,a5,!1,a5,a5,!0,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,a5,C.o,a5)],r),C.v,a5,C.b,C.j,4,C.c)],r)
a6=a8.b/a6>=610
if(a6)x.push(E.FQ(R.lT(a5,B.a([new R.fu(a5,a5,B.a([new A5.aP2(S.m7,v,a5),A1.iH,t],r))],y.S),G.e2q,S.dC,S.a0G),!1,L.iN,a5,a5,a5))
else C.d.D(x,B.a([E.FQ(v,!1,L.iN,a5,a5,a5),E.FQ(t,!1,a5,a5,a5,a5)],r))
if(a6)x.push(F.D(B.a([F.R(u.$1(B.a([l,g,a0],r)),6),F.R(u.$1(B.a([a3,a4],r)),5)],r),C.v,a5,C.b,C.j,20,a5,a5))
else C.d.D(x,B.a([l,g,a3,a4,a0],r))
return u.$1(x)},
$S:10}
A.lNt.prototype={
$1(d){return d.y},
$S:z+1}
A.lNu.prototype={
$0(){return this.a.bw(H.d7)},
$S:0}
A.lNv.prototype={
$0(){return this.a.du(this.b)},
$S:0}
A.lNw.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=this.a,n=o.a.c.b.b,m=new D.e(n).j("Recent activity","\u0622\u062e\u0631 \u0627\u0644\u0645\u0633\u062a\u062c\u062f\u0627\u062a","\u6700\u8fd1\u306e\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3","Letzte Aktivit\xe4ten")
n=new D.e(n).j("No activity yet.","\u0644\u0627 \u064a\u0648\u062c\u062f \u0646\u0634\u0627\u0637 \u0628\u0639\u062f.","\u30a2\u30af\u30c6\u30a3\u30d3\u30c6\u30a3\u306f\u307e\u3060\u3042\u308a\u307e\u305b\u3093\u3002","Noch keine Aktivit\xe4t.")
x=B.a([],y.f)
for(w=J.P(o.a.c.z.a[0]),v=e.b;w.B();){u=w.gF()
t=o.a.c
s=t.b.b
r=u.a
t=new D.e(s).l5(u,t.cZ(r[3]))
s=o.a.c.b.b
q=D.aW(r[4],s)
r=r[0]
v.toString
x.push(new E.Kb(new B.N(t,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.N(q,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p),new B.N(new D.e(s).oW(r,v),p,p,p,p,p,p,p,p,p,p,p,p,p,p,p,p)))}return A.nRY(o,"feed",m,n,x)},
$S:74}
A.lO_.prototype={
$1(d){return B.h(d,C.k,null,C.b,C.j,16,C.c)},
$S:60}
A.lIX.prototype={
$1(d){var x=this.a
x=x==null?null:x.b
return d.a!==x},
$S:z+1}
A.lIZ.prototype={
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
return B.ae(A.mbQ(null,new A.lJ0(p,v.c),new D.e(s.b.b).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),o,t,y.N),$async$$0)
case 2:q=e
if(p.c!=null&&q!=null){p=p.a.c
o=p.a
o.o3(q)
p.z=o.giU()
p.W()}return B.ap(null,w)}})
return B.aq($async$$0,w)},
$S:9}
A.lJ0.prototype={
$1(d){var x,w,v,u,t,s,r=null,q=this.a,p=q.a.c.b.b,o=new D.e(p).j("Search tasks","\u0627\u0644\u0628\u062d\u062b \u0641\u064a \u0627\u0644\u0645\u0647\u0627\u0645","\u30bf\u30b9\u30af\u3092\u691c\u7d22","Aufgaben durchsuchen")
p=new D.e(p).j("No matching tasks","\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0647\u0627\u0645 \u0645\u0637\u0627\u0628\u0642\u0629","\u4e00\u81f4\u3059\u308b\u30bf\u30b9\u30af\u306f\u3042\u308a\u307e\u305b\u3093","Keine passenden Aufgaben")
x=B.a([],y.c)
for(w=this.b,v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s=q.a.c
x.push(new P.bV(D.aW(t.b,s.b.b),r,r,new A.lJ_(d,t),s.c7(t.d),C.ap,r,!0,r))}return new A.aXY(x,o,p,r)},
$S:z+28}
A.lJ_.prototype={
$0(){B.aB(this.a,!1).aR(this.b.a)
return null},
$S:0}
A.lJ1.prototype={
$1(d){var x,w=this,v=null,u=w.a,t=u.a.c.b.b,s=w.b
s=s==null?C.ac:d.dX(s.a)
x=new D.e(t).of(s)
u=new D.e(u.a.c.b.b).oO(x)
return W.cK(C.F,B.J(v,v,v,B.d(x,L.ji,v,v,v,v,v,v,v,v,w.c.a.v9(w.d.k2,Aa.a6,44,1.05),v,C.U,v,v,v),!1,v,v,v,v,v,!0,v,!1,v,v,v,v,v,v,"stint-elapsed",v,v,v,v,v,v,u,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,v,C.o,v),V.aB)},
$S:95}
A.lIY.prototype={
$2(d,e){var x=e.b
x.toString
return this.a.$1(x)},
$S:74}
A.lG_.prototype={
$0(){var x=this.b
return this.a.a.c.iO(B.a([x.a],y.s),!x.y)},
$S:0}
A.lFZ.prototype={
$3(d,e,f){var x,w,v,u=this,t=null,s=u.a,r=s.y,q=r||e.k(0,C.B),p=e.k(0,C.t),o=u.b,n=u.c,m=n.c
if(q){m.toString
m=E.c5(m)
x=E.FR(o,!1,(m==null?$.c1():m).ax.a.b)}else{m.toString
m=E.c5(m)
x=E.qp(o,!1,(m==null?$.c1():m).ax.a.b)}m=x.t0(p?o.fx:t)
if(r)o=B.b6(A_.cW,t,t,o.Q,t,t,t,t,t,t,t,16,t,t)
else o=new E.pE(p||e.k(0,C.T),7,t,t)
o=B.b8(B.Q(o,t,t),24,t)
w=D.aW(s.b,n.a.c.b.b)
v=n.c
v.toString
v=E.c5(v)
if(v==null)v=$.c1()
r=r?C.kj:C.aL
r=B.d(w,t,t,t,t,t,t,t,t,t,v.b.d.cvb(r,C.a8),t,t,t,t,t)
v=n.a.c.c7(s.d)
n=n.c
n.toString
n=E.c5(n)
w=y.p
w=B.a([new E.jn(m,o,new I.ay("today-plan-lead-"+s.a,y.O)),F.R(B.h(B.a([r,B.d(v,t,t,t,t,t,t,t,t,t,(n==null?$.c1():n).b.e,t,t,t,t,t)],w),C.v,t,C.b,C.j,2,C.c),1)],w)
if(u.d)w.push(new E.pE(!0,9,t,At.kR))
return new B.n(As.uV,F.D(w,C.h,t,C.b,C.j,12,t,t),t)},
$S:328}
A.lH3.prototype={
$2(d,e){var x,w,v,u,t,s=this,r=B.S(d,C.z)
r=r==null?null:r.gR()
r=(r==null?C.x:r).a_(230)
x=s.c
w=new A.lH4(s.a,s.b,d,d.q(y.I).w===C.D,e.b<r,x,s.d)
r=B.a([],y.p)
for(x=I.a_(x,0,y.L),v=J.P(x.a),x=x.b,u=new I.a0(v,x);u.B();){t=u.c
t=t>=0?new B.v(x+t,v.gF()):B.M(B.Y())
r.push(w.$2(t.a,t.b))}return B.h(r,C.k,null,C.b,C.j,0,C.c)},
$S:10}
A.lH4.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=r.a,o=e.a,n=F.bo(o,q,q,q,q,p.d,q,q,q),m=r.b,l=m==="blocks"?C.U:r.c.q(y.I).w,k=e.c
l=B.jx(k,l)
p=p.e
x=r.e
w=F.bo(l,q,q,q,!1,p,r.d!==x?C.nc:C.mx,q,q)
l=e.b
v=y.aX
v=B.v4(new B.iP(B.a([k,o,l],y.bU),v),new A.lH5(),v.l("b7.E"),y.aD).aD(0,", ")
o=y.p
k=B.a([],o)
u=r.f
if(d<u.length-1){t=r.r.c
t.toString
t=E.c5(t)
k.push(new B.dm(11,11,q,0,2,q,new B.aA((t==null?$.c1():t).a.ay,!0,q,q),q))}u=d===u.length-1?0:24
t=r.r
s=t.c
s.toString
s=E.c5(s)
if(s==null)s=$.c1()
t=t.c
t.toString
t=E.c5(t)
m=B.Q(B.b1(C.K,G.b8M,C.C,q,q,new B.ai(s.a.d,q,A2.e4((t==null?$.c1():t).a.ay,-1,C.O,1.5),q,q,q,q,C.bD),q,22,new I.ay("today-"+m+"-lead-"+d,y.O),q,q,q,q,22),q,q)
t=B.a([],o)
if(x)C.d.D(t,B.a([n,w],o))
else t.push(F.D(B.a([F.R(n,1),w],o),C.ds,q,C.b,C.j,8,C.aN,q))
l.toString
t.push(F.bo(l,q,q,q,q,p,q,q,q))
k.push(new B.n(new B.K(0,0,0,u),F.D(B.a([new B.u(24,q,m,q),F.R(B.h(t,C.v,q,C.b,C.j,0,C.c),1)],o),C.v,q,C.b,C.j,12,q,q),q))
return B.J(q,q,q,new B.ac(C.N,q,C.a0,C.m,k,q),!0,q,q,q,q,q,!0,q,!1,q,q,q,q,q,q,q,q,q,q,q,q,q,v,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,C.o,q)},
$S:z+29}
A.lH5.prototype={
$1(d){return d.c},
$S:1206}
A.lVZ.prototype={
$2(d,e){return new B.bx(new A.lVX(this.a,e),null,$.hz.h1$,null)},
$S:320}
A.lVX.prototype={
$2(d,e){return this.a.ciD(d,this.b)},
$S:12}
A.lVS.prototype={
$1(d){return A.eww(this.a,d,this.b,this.c).b},
$S:32}
A.lVT.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.lVU.prototype={
$1(d){return Math.ceil(A.eww(this.a,d,this.b,1/0).a)},
$S:32}
A.lVV.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.lVW.prototype={
$3(d,e,f){var x=this,w=null,v=x.a.a,u=x.b
return new E.k3(E.qT(v,v.k1,10),new B.n(new B.K(u,10,u,10),B.h(B.a([new B.a6(!0,new B.u(w,x.c,B.d(e,w,w,w,w,w,w,w,w,w,x.d,w,w,w,w,w),w),w),W.cK(C.F,new B.u(x.e,w,B.d(f,w,w,w,w,w,w,e+", "+f,w,w,x.f,w,w,w,w,w),w),V.aB)],y.p),C.v,w,C.b,C.j,5,C.c),w),w,new I.ay("today-stat-"+d,y.O))},
$S:553}
A.ixu.prototype={
$2(d,e){var x=e.d
x=!(x<1/0)||x>=100?4:2
return this.a.ciB(d,x)},
$S:10}
A.ixl.prototype={
$1(d){var x=$.dp()
return B.an(d)===B.an(x)&&B.aw(d)===B.aw(x)&&B.aG(d)===B.aG(x)},
$S:142}
A.ixm.prototype={
$1(d){return A.eww(this.a,d,this.b,1/0).a},
$S:32}
A.ixn.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.ixo.prototype={
$2(d,e){return d>e?d:e},
$S:40}
A.ixt.prototype={
$1(d){return this.a.c.aY(C.i.a3(d*60))},
$S:4}
A.ixp.prototype={
$1(d){return A.eww(this.a,this.b.$1(d.a),this.c,1/0).a},
$S:z+30}
A.ixq.prototype={
$2(d,e){return d>e?d:e},
$S:15}
A.ixs.prototype={
$1(d){var x=this.b[C.i.a3(d)]
return this.a.c.gcs()[B.b5(x)-1]},
$S:4}
A.ixr.prototype={
$2(d3,d4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,c0,c1,c2,c3,c4,c5,c6=this,c7=null,c8=d4.b,c9=y.c0.a(d4.e),d0=Math.abs(c9.gka()),d1=d4.y,d2=d1==null?c7:d1.b
d1=d3.q(y.I).w
x=d4.as.k(0,C.t)
w=d2!=null
v=w&&c9.dP(0,d2)>c8.gb5().a!==(d1===C.D)
d1=c6.b
u=d1.k1
t=E.qT(d1,u,10)
s=c6.c===0
r=y.o
if(s){r=B.a([],r)
for(q=d4.w,p=q.length,o=c8.d,n=0;n<q.length;q.length===p||(0,B.H)(q),++n){m=q[n]
if(m.a===0)r.push(new B.v(m,o))}l=r}else{r=B.a([],r)
for(q=d4.w,p=q.length,n=0;n<q.length;q.length===p||(0,B.H)(q),++n){m=q[n]
r.push(new B.v(m,m.b))}l=A.oQg(r,c6.d*1.6,y.ck)}r=x?t.t0(d1.fx):t
q=y.p
p=B.a([],q)
if(s){s=c8.a
o=c8.b
p.push(B.dJ(c7,B.Q(B.d(c6.a.c.j("No time logged this week","\u0644\u0627 \u062a\u0648\u062c\u062f \u0633\u0627\u0639\u0627\u062a \u0645\u0633\u062c\u0651\u0644\u0629 \u0647\u0630\u0627 \u0627\u0644\u0623\u0633\u0628\u0648\u0639","\u4eca\u9031\u306e\u8a18\u9332\u306f\u3042\u308a\u307e\u305b\u3093","Diese Woche keine Zeit erfasst"),c7,c7,c7,c7,c7,c7,c7,c7,c7,c6.e,C.a1,c7,c7,c7,c7),c7,c7),c8.d-o,c7,s,c7,o,c8.c-s))}for(s=l.length,o=c8.a,k=c8.c-o,j=c6.f,i=12+c6.r,h=i-10,g=c6.d/2,f=c6.e,n=0;n<l.length;l.length===s||(0,B.H)(l),++n){e=l[n]
d=e.b
C.d.D(p,B.a([new B.lQ(o,d-0.5,c7,c7,k,1,new B.aA(j.C(0.14),!0,c7,c7),c7),new B.dm(4,d-g,c7,c7,h,c7,new W.iG(V.aB,C.aK,new B.N(e.a.c,c7,f,c7,c7,c7,c7,!1,c7,c7,c7,c7,c7,c7,c7,c7,c7),c7),c7)],q))}for(s=I.a_(C.d.gcN(d4.x).b,0,y.cJ),o=J.P(s.a),s=s.b,k=new I.a0(o,s),h=y.O,g=c6.a,e=g.c,a0=c6.Q,a1=c6.y+8<=d0,a2=d0/2,a3=c8.d,a4=d4.f,a5=c8.b,a6=a3-a5,g=g.d,a7=d0*0.34,a8=d0*0.68,a9=d4.a.b-a3,b0=c6.w,b1=c6.x,b2=c6.z,b3=e.a===H.ao;k.B();){b4=k.c
b4=b4>=0?new B.v(s+b4,o.gF()):B.M(B.Y())
b5=b4.a
b6=b4.b
b4=b6.a
b7=c9.dP(0,b4)
b8=j.C(u.cO()>0.4?0.09:0.1)
b9=new B.aj(2,2)
c0=c9.dP(0,b4)
if(g[b5]===0)c1=2
else{c1=b6.b
c1.toString
c1=C.i.G(a3-a4.dP(0,c1),1,a6)}c2=""+b5
c3=d2===b5||b5===b0?b1:j
c4=new B.aj(2,2)
b4=c9.dP(0,b4)
if(a1)c5=b2[b5]
else{c5=a0[b5]
c5=(b3?H.ce[B.b5(c5)-1]:e.gcs()[B.b5(c5)-1])[0]}C.d.D(p,B.a([new B.lQ(b7-a7,a5,c7,c7,a8,a6,new B.ad(new B.ai(b8,c7,c7,new B.dL(b9,b9,b9,b9),c7,c7,c7,C.V),C.S,c7,c7),c7),new B.lQ(c0-a7,c7,c7,a9,a8,c1,new B.ad(new B.ai(c3,c7,c7,new B.dL(c4,c4,c4,c4),c7,c7,c7,C.V),C.S,c7,new I.ay("today-day-slot-"+c2,h)),c7),new B.lQ(b4-a2,c7,c7,6,d0,c7,new B.d7(C.K,c7,c7,new B.N(c5,c7,f,c7,c7,c7,c7,c7,c7,c7,1,c7,c7,c7,c7,c7,new I.ay("today-day-label-"+c2,h)),c7),c7)],q))}if(w){c9=v?i:c7
w=v?c7:12
d1=A2.e4(d1.ay,-1,C.O,1)
s=B.b3(3)
a0=a0[d2]
a0=e.gcs()[B.b5(a0)-1]
q=b3?"\u060c ":" \xb7 "
p.push(new B.dm(c9,5,w,c7,c7,c7,new B.ad(new B.ai(u,c7,d1,s,c7,c7,c7,C.V),C.S,new B.n(Av.Ky,B.d(a0+q+e.aY(g[d2]),c7,c7,c7,c7,c7,c7,c7,c7,c7,c6.as.b.e.u(j),c7,c7,c7,c7,c7),c7),c7),c7))}return new E.k3(r,new B.ac(C.N,c7,C.a0,C.m,p,c7),c7,L.iO)},
$S:z+31}
A.m0A.prototype={
$1(d){return new E.a2l(d,null)},
$S:z+33}
A.m0i.prototype={
$1(d){var x=null,w=this.a.a.c.b.b,v=B.d(new D.e(w).j("Unsaved changes","\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u063a\u064a\u0631 \u0645\u062d\u0641\u0648\u0638\u0629","\u672a\u4fdd\u5b58\u306e\u5909\u66f4","Ungespeicherte \xc4nderungen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),u=B.d(new D.e(w).j("Save your changes before leaving this task?","\u0647\u0644 \u062a\u0631\u064a\u062f \u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a \u0642\u0628\u0644 \u0645\u063a\u0627\u062f\u0631\u0629 \u0627\u0644\u0645\u0647\u0645\u0629\u061f","\u3053\u306e\u30bf\u30b9\u30af\u3092\u96e2\u308c\u308b\u524d\u306b\u5909\u66f4\u3092\u4fdd\u5b58\u3057\u307e\u3059\u304b\uff1f","\xc4nderungen speichern, bevor du diese Aufgabe verl\xe4sst?"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)
return E.ezS(B.a([E.eze(B.d(new D.e(w).j("Cancel","\u0625\u0644\u063a\u0627\u0621","\u30ad\u30e3\u30f3\u30bb\u30eb","Abbrechen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,new A.m00(d)),E.jw(B.d(new D.e(w).j("Discard","\u062a\u062c\u0627\u0647\u0644","\u7834\u68c4","Verwerfen"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,!0,x,new A.m01(d)),E.HT(!1,B.d(new D.e(w).j("Save changes","\u062d\u0641\u0638 \u0627\u0644\u062a\u063a\u064a\u064a\u0631\u0627\u062a","\u5909\u66f4\u3092\u4fdd\u5b58","\xc4nderungen speichern"),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x),x,x,new A.m02(d))],y.p),u,v)},
$S:z+6}
A.m00.prototype={
$0(){B.aB(this.a,!1).aR(null)
return null},
$S:0}
A.m01.prototype={
$0(){B.aB(this.a,!1).aR(!1)
return null},
$S:0}
A.m02.prototype={
$0(){B.aB(this.a,!1).aR(!0)
return null},
$S:0}
A.m1g.prototype={
$0(){return this.a.bw(this.b)},
$S:0}
A.lZU.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.a,o=p.a.c
if(!o.f){o=o.b.b
x=B.d(new D.e(o).j("You\u2019re signed out","\u062a\u0645 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c","\u30ed\u30b0\u30a2\u30a6\u30c8\u3057\u307e\u3057\u305f","Du bist abgemeldet"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q)
return A.aY7(E.bue(E.HT(!1,B.d(new D.e(o).j("Return to the studio","\u0627\u0644\u0639\u0648\u062f\u0629 \u0625\u0644\u0649 \u0627\u0644\u0627\u0633\u062a\u0648\u062f\u064a\u0648","\u30b9\u30bf\u30b8\u30aa\u306b\u623b\u308b","Zur\xfcck ins Studio"),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,q,new A.lZF(p)),q,x),q,!0,q)}switch(o.r.a){case 0:o=A.oF7(p)
break
case 1:o=A.ow4(p)
break
case 2:o=A.oCP(p)
break
case 3:o=A.oCO(p)
break
default:o=q}x=B.a([],y.cV)
for(w=I.a_(B.a([new B.v(p.w,K.aG),new B.v(p.x,K.bq),new B.v(p.y,K.bq),new B.v(p.z,K.aG)],y.U),0,y.b),v=J.P(w.a),w=w.b,u=new I.a0(v,w);u.B();){t=u.c
t=t>=0?new B.v(w+t,v.gF()):B.M(B.Y())
s=t.a
r=t.b
t=p.a.c.b.b
x.push(new E.a2m(r.a,new D.e(t).gkh()[s].a,new D.e(t).gkh()[s].b,r.b))}w=p.a.c
v=w.CW
return E.ns9(p.ciE(o),w.gpH(),v,x)},
$S:135}
A.lZF.prototype={
$0(){var x=this.a.a.c
x.f=!0
x.fc(H.bj)
return null},
$S:0}
A.lYr.prototype={
$1(d){return this.a.bw(H.bJ[d])},
$S:2}
A.lYp.prototype={
$3(d,e,f){var x,w,v,u,t,s=null,r=f.b,q=r===K.bM,p=f.a,o=p.k(0,C.Y),n=o||p.k(0,C.B),m=this.a,l=m.c
l.toString
l=E.c5(l)
x=(l==null?$.c1():l).a
l=n?E.FR(x,!1,10):E.qp(x,!1,10)
w=l.t0(p.k(0,C.t)?x.fx:s)
l=x.Q
v=B.mY(e.b,new B.bb(17,s,s,s,s,l,s,s,s),s)
u=new E.pE(o,6,s,s)
p=q?C.W:C.a1
m=m.c
if(q){m.toString
m=E.c5(m)
m=(m==null?$.c1():m).b.d}else{m.toString
m=E.c5(m)
m=(m==null?$.c1():m).b.e}t=B.d(e.a,s,s,s,s,s,s,s,s,s,m.u(l),p,s,s,s,s)
p=q?10:7
m=q?12:3
l=y.p
if(q)r=F.D(B.a([u,v,F.R(t,1)],l),C.h,s,C.b,C.j,9,s,s)
else{l=B.a([F.D(B.a([v,u],l),C.h,s,C.bL,C.j,5,s,s)],l)
if(r===K.bl)l.push(t)
r=B.h(l,C.h,s,C.b,C.f,3,C.c)}return new B.n(B0.di,new E.k3(w,new B.n(new B.K(m,p,m,p),r,s),s,s),s)},
$S:z+34}
A.lYq.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p="Fieldwork Studio",o=e.a
if(o===K.bl){o=B.S(d,C.z)
x=o==null?q:o.gR()
if(x==null)x=C.x
w=new A.lYs(this.a,x,d)
o=B.a([],y.p)
for(v=e.b,u=0;u<4;++u){t=H.bJ[u]
o.push(new F.br(w.$1(t),C.a9,v[t.a],q))}return new E.E6(q,q,I.er(!0,new B.n(B1.z4,F.D(o,C.h,q,C.b,C.j,0,q,q),q),!0,!1,C.H,!0,!1),q)}s=o===K.bM
o=s?240:72
if(s){v=this.a
r=v.c
r.toString
r=E.c5(r)
r=(r==null?$.c1():r).d.d
if(r==null)r=0.7
v=v.c
v.toString
v=E.c5(v)
v=F.D(B.a([Z.aiA,new F.at(1,C.R,new AM.bD(r,B.d("Stint",q,q,q,q,q,q,q,q,q,(v==null?$.c1():v).b.c.cm(C.ag),q,q,q,q,q),q),q)],y.p),C.h,q,C.b,C.j,9,q,q)}else v=B4.aa6
v=B.a([new B.u(q,56,new B.n(B3.jp,v,q),q)],y.p)
if(s)v.push(new E.a2h(B.d(new D.e(this.a.a.c.b.b).j(p,"\u0627\u0633\u062a\u0648\u062f\u064a\u0648 \u0641\u064a\u0644\u062f\u0648\u0631\u0643","\u30d5\u30a3\u30fc\u30eb\u30c9\u30ef\u30fc\u30af\u30fb\u30b9\u30bf\u30b8\u30aa",p),q,q,q,q,q,q,q,q,q,q,q,q,q,q,q),q,q,q))
C.d.D(v,e.b)
return new B.u(o,q,new E.E6(q,q,I.er(!0,new B.n(B2.a7A,B.h(v,C.k,q,C.b,C.j,0,C.c),q),!0,!1,C.H,!0,!0),q),q)},
$S:z+35}
A.lYs.prototype={
$1(d){var x,w,v=null,u=this.b
if(u.a_(1)<=1.4)return 1
x=this.a
w=new D.e(x.a.c.b.b).NW(d)
x=x.c
x.toString
x=E.c5(x)
return C.i.cd(AW.ks(v,B.bf(v,v,v,v,v,v,v,v,v,(x==null?$.c1():x).b.e,w),this.c.q(y.I).w,u)+14)},
$S:z+36}
A.hJf.prototype={
$2(d,e){var x=null,w=this.a,v=w.gfw().b,u=new A.hJh(w),t=new A.hJr(v),s=t.$1(C.af),r=t.$1(C.I),q=x
switch(v.a.a){case 0:break
case 1:q=C.af
break
case 2:q=C.I
break}return E.nrK(q,new A.hIV(w,v),r,!1,x,new B.lN(v.b.b,x,x),x,new A.hIW(u),new A.hIX(u),L.ia,s,"Stint")},
$S:z+37}
A.hJh.prototype={
$0(){var x=this.a
return new A.cmG(x.gfw(),x.e)},
$S:43}
A.hJr.prototype={
$1(d){var x=this.a,w=E.o63(x.r,x.f,d)
if(x.c)return w.lD(B6.i_)
return w},
$S:z+38}
A.hIW.prototype={
$1(d){return B.a([A.nlq(new A.hIC(this.a))],y.ci)},
$S:153}
A.hIC.prototype={
$1(d){return this.a.$0()},
$S:7}
A.hIX.prototype={
$1(d){return A.nlq(new A.hIB(this.a))},
$S:103}
A.hIB.prototype={
$1(d){return this.a.$0()},
$S:7}
A.hIV.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=this.b,o=B.a2(d,q,y.w).w,n=p.d
if(n==null){n=B.S(d,C.z)
n=n==null?q:n.gR()
if(n==null)n=C.x}else n=new B.c0(n)
n=o.oJ(!0,n)
o=y.C
x=y.aI
w=B.az(o,x)
for(v=[!1,!0],u=this.a,t=0;t<2;++t){s=v[t]
r=!s
w.D(0,B.bT([new B.cH(C.fa,r,!1,!1,s,C.aO),new A.hID(u),new B.cH(C.cT,r,!1,!1,s,C.aO),new A.hIE(u)],o,x))}return new O.hn(p,B.hx(new Ao.hw(w,e,q),n),q)},
$S:z+25}
A.hID.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.i8()},
$S:0}
A.hIE.prototype={
$0(){var x=this.a.e.gbd()
return x==null?null:x.UR()},
$S:0}
A.md8.prototype={
$3(d,e,f){return this.a.$1(d)},
$S:131};(function aliases(){var x=A.cqX.prototype
x.by1=x.m})();(function installTearOffs(){var x=a._instance_0u
x(A.c0g.prototype,"giv","cf",3)
var w
x(w=A.brG.prototype,"gUQ","UR",2)
x(w,"gip","ed",3)
x(w,"gkT","i8",2)})();(function inheritance(){var x=a.mixinHard,w=a.inheritMany,v=a.inherit
w(B.i,[A.aXY,A.ckr,A.duf,A.epm,A.drA])
w(B.d8,[A.ezw,A.ezs,A.ezv,A.iFT,A.iFU,A.iIz,A.iIA,A.iIB,A.iIC,A.iID,A.iIE,A.iIF,A.iIG,A.iII,A.iIJ,A.lAO,A.kgo,A.kgG,A.jg7,A.jg6,A.jg5,A.jfI,A.jfH,A.jfF,A.jfG,A.jft,A.jfs,A.jfr,A.jfq,A.jfp,A.jfL,A.jfk,A.jfl,A.jfB,A.jfK,A.jg1,A.jfS,A.jfT,A.jfU,A.jfV,A.jg0,A.jfX,A.mcN,A.mcO,A.mcf,A.lBt,A.lBs,A.lBr,A.lBq,A.lBy,A.lBx,A.lBI,A.lBK,A.lBL,A.lBM,A.lBN,A.lBO,A.lBQ,A.iOD,A.iOE,A.iOF,A.lNt,A.lO_,A.lIX,A.lJ0,A.lJ1,A.lFZ,A.lH5,A.lVS,A.lVU,A.lVW,A.ixl,A.ixm,A.ixt,A.ixp,A.ixs,A.m0A,A.m0i,A.lYr,A.lYp,A.lYs,A.hJr,A.hIW,A.hIC,A.hIX,A.hIB,A.md8])
w(B.dV,[A.ezt,A.ezr,A.ezu,A.iFj,A.iFk,A.iKQ,A.iKt,A.iIK,A.jg4,A.jfJ,A.jfE,A.jfD,A.jfz,A.jfY,A.jfW,A.m4E,A.lBR,A.lBP,A.iOT,A.lNQ,A.lNw,A.lIY,A.lH3,A.lH4,A.lVZ,A.lVX,A.lVT,A.lVV,A.ixu,A.ixn,A.ixo,A.ixq,A.ixr,A.lZU,A.lYq,A.hJf,A.hIV])
w(B.k,[A.cjw,A.aU1,A.cku,A.bRm,A.cmG])
w(B.m,[A.c0g,A.c0J,A.cqX,A.brG,A.d8Z])
w(B.dR,[A.jfu,A.jfv,A.jfw,A.jfx,A.jfy,A.jfM,A.jfm,A.jfj,A.jfn,A.jfo,A.jfi,A.jfh,A.jfA,A.jfC,A.jg2,A.jg3,A.jfR,A.jfQ,A.jfP,A.jfO,A.jfZ,A.jg_,A.mcg,A.lBS,A.lBu,A.lBz,A.lBw,A.lBJ,A.lBA,A.lBB,A.lBH,A.lBG,A.lBF,A.lBE,A.lBD,A.lBC,A.iO4,A.iO3,A.iO2,A.lOP,A.lNu,A.lNv,A.lIZ,A.lJ_,A.lG_,A.m00,A.m01,A.m02,A.m1g,A.lZF,A.hJh,A.hID,A.hIE])
v(A.elh,A.cqX)
x(A.cqX,B.dt)})()
B.cz(b.typeUniverse,JSON.parse('{"aXY":{"i":[],"b":[]},"cjw":{"k":[],"b":[]},"aU1":{"k":[],"b":[]},"c0J":{"m":["aU1"]},"cku":{"k":[],"b":[]},"brG":{"m":["cmG"]},"bRm":{"k":[],"b":[]},"cmG":{"k":[],"b":[]},"c0g":{"m":["cjw"]},"ckr":{"i":[],"b":[]},"duf":{"i":[],"b":[]},"elh":{"m":["cku"]},"epm":{"i":[],"b":[]},"drA":{"i":[],"b":[]},"d8Z":{"m":["bRm"]}}'))
var y=(function rtii(){var x=B.L
return{h:x("eT"),q:x("qS<eT>"),M:x("qS<en>"),R:x("qS<uC>"),i:x("qS<xd>"),V:x("qS<A>"),Y:x("qo<eT>"),x:x("qo<ef>"),E:x("qo<l>"),u:x("qo<ek>"),J:x("qo<el>"),G:x("qo<r>"),L:x("Kb"),k:x("aX"),D:x("jg"),I:x("e3"),m:x("cl<x,pj>"),Q:x("o<MZ>"),A:x("o<qS<eT>>"),_:x("o<qS<en>>"),B:x("o<qS<uC>>"),W:x("o<qS<xd>>"),a:x("o<qS<A>>"),K:x("o<qo<eT>>"),r:x("o<qo<ef>>"),P:x("o<qo<l>>"),d:x("o<qo<ek>>"),j:x("o<qo<el>>"),ae:x("o<qo<r>>"),X:x("o<QM>"),f:x("o<Kb>"),cV:x("o<a2m>"),bT:x("o<f>"),g:x("o<aX>"),e:x("o<cG>"),aa:x("o<dd>"),c:x("o<bV>"),aJ:x("o<cW>"),T:x("o<dU>"),U:x("o<+(dO<m<k>>,jv)>"),o:x("o<+(eW,r)>"),a8:x("o<+glyph,name,run(j,l,~())>"),ci:x("o<d5<@>>"),s:x("o<l>"),S:x("o<fu>"),p:x("o<b>"),n:x("o<r>"),bU:x("o<b?>"),bs:x("al<fk>"),z:x("al<m<k>>"),dc:x("al<c0J>"),t:x("al<brG>"),cd:x("b2<aX,l>"),Z:x("b2<l,r>"),w:x("eU"),aw:x("en"),c0:x("EW"),cJ:x("cG"),ck:x("eW"),b:x("+(dO<m<k>>,jv)"),aL:x("+glyph,name,run(j,l,~())"),C:x("h_"),aV:x("ef"),N:x("l"),cL:x("ek"),b3:x("el"),aC:x("uC"),aG:x("xd"),v:x("lD<l>"),O:x("ay<l>"),aX:x("iP<N>"),l:x("b"),F:x("aUz"),y:x("A"),cb:x("r"),bL:x("x"),cM:x("a8?"),aD:x("l?"),H:x("~"),aI:x("~()")}})();(function constants(){var x=a.makeConstList
G.b8M=new E.pE(!1,10,null,null)
G.b9e=new E.abG(null,24,null)
G.cof=new B.K(12,11,12,11)
G.dCL=new B.c4(Ab.k3,17,null,null,null,null,null,null,null,null,null,null,null,null)
G.dCZ=new B.c4(A7.FV,16,null,null,null,null,null,null,null,null,null,null,null,null)
G.dDR=new B.c4(Ar.pk,14,null,null,null,null,null,null,null,null,null,null,null,null)
G.dPl=x([AY.aa2,AZ.v4,B_.r7,A7.FV],B.L("o<j>"))
G.cwW=new R.S0(6)
G.cwV=new R.S0(5)
G.e2q=new B.cl([0,G.cwW,1,AD.aA1,2,G.cwV],y.m)
G.cwT=new Aw.wF(10)
G.e4w=new B.cl([1,G.cwT],y.m)
G.fl3=new B.aJ(AB.tj,B.L("aJ<h3?>"))
G.eUD=new B.E(48,64)
G.fkK=new B.aJ(G.eUD,B.L("aJ<E?>"))
G.euD=new A8.bg(null,null,null,null,null,null,null,null,null,G.fl3,G.fkK,null,null,null,null,null,null,null,null,null,null,null,null,A9.aS)
G.ev1=new A8.bg(null,null,null,null,null,null,null,null,null,AT.b4N,null,null,null,null,null,null,null,null,null,null,null,null,null,A9.aS)
G.fcQ=new AN.aQh(68,48,null)})();(function lazyInitializers(){var x=a.lazyFinal
x($,"pfJ","obt",()=>{var w,v,u,t,s=B.a([],B.L("o<oL>"))
for(w=$.nrl(),v=w.length,u=0;u<w.length;w.length===v||(0,B.H)(w),++u){t=w[u]
s.push(O.wa(t.a,C.d.gai(t.c),t.b))}return s})})()};
(a=>{a["6/fgNHUdTYymlYxgoXil2Ni4jDo="]=a.current})($__dart_deferred_initializers__);