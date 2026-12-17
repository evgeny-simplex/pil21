(symbols '(llvm))

(local) (site1 site2 new1 new2 twoSites)

(de T i64 site1 ())
(de T i64 site2 ())
(de T i64 new1 ())
(de T i64 new2 ())

(patch
   (twoSites (site1) (new1))
   (twoSites (site2) (new2)) )

(de i64 twoSites ()
   (+ (site1) (site2)) )
