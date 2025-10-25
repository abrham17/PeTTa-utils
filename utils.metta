;; Helper functions that are going to be useful for writing any metta code
(: ~= (-> Atom Atom Bool))
(= (~= $a $b) (not (== $a $b)))
(= (pow-math $x)
    (if (== $x 0)
         1
         (* $x (pow-math (- $x 1)))
    )
)


(= (floor-math $x)
    (if (== $x ())
        ()
        (if (< $x 0)
            (let* (
                ($y (- $x))
                ($fy (floor-math $y))
                ($isInt (== $y $fy))
            )
                (if $isInt
                    (- $fy)
                    (- (+ $fy 1))
                )
            )
            ;; non-negative numbers
            (if (< $x 1)
                0
                (+ 1 (floor-math (- $x 1)))
            )
        )
    )
)

;; INFO: Uncomment for the use of MeTTaLog.
;; (: >= (-> Number Number Bool))
;; (= (>= $a $b) (or (== $a $b) (> $a $b)))

;Function to cocatinate two tuples (A B) (C D) ==> (A B C D)
;(: cocatTuple (-> Expression Expression Expression))
(= (concatTuple $x $y)
    (union $x $y)
)

(: ++ (-> Expression Expression Expression))
(= (++ $x $y)
   (case ((isSymbol $x) (isSymbol $y))
      (
        ((True True)  ($x $y))
        ((True False) (cons $x $y))
        ((False True) (appendAtom $y $x))
        ((False False)  (foldr cons $y $x)))))

; a helper function to the isConsistentExp function.
; a function which simplifies nested logical negations by reducing them to their simplest form. 
(= (Not $a)
    (if (== (get-type $a) Symbol)
        (NOT $a)
        (if (== (get-type $a) Expression)
            (case $a
                (
                    ( (NOT $b) (if (== (get-type $b) Symbol) $b (Not $b)))
                )
        )
    False
)
)
)

; a helper function to the isConsistentExp function.
; a function which checks if an element is member of a tuple.
(: isZero (-> Number Bool))
(= (isZero $x) (== $x 0))

;; It will return True if greater than 10.
(: greaterThanTen (-> Number Bool))
(= (greaterThanTen $x) (> $x 10))

;; It will decrement the input by 1.
(: decrement (-> Number Number))
(= (decrement $x) (- $x 1))

;; It will increment the input by 1.
(: increment (-> Number Number))
(= (increment $x) (+ $x 1))

;; A function that turns every atom to unit
(: transformToUnit (-> Atom Atom))
(= (transformToUnit $x) ())

(: isMember (-> $a $aa Bool))

(= (isMember $x $list)
    (let $netVal (intersection ($x) $list) (not (== $netVal ())))
)
; This function assumes it receives a set1 and set2 expression as parameters.
; It then removes similar elements found in set2 that already exist in set1.
; The function uses isMember from general helpers functions.

(: setDifference (-> Expression Expression Expression))
(= (setDifference $set1 $set2) 
    (if (== $set1 ()) () ; Base case: return empty set when $set1 is empty
        (let* (
            ($head (car-atom $set1))  ; Extract the head of set1
            ($tail (cdr-atom $set1))  ; Extract the tail of set1
            ($newtail (setDifference $tail $set2))  ; Recursively process the tail
        )
            ; Check if the $head is in set2, if so, skip it

            (if (isMember $head $set2)
                $newtail 
                ; Otherwise, add the head to the new tail, avoiding unnecessary parentheses
                (if (== (get-type $newtail) Expression) (cons $head $newtail) $head)  ; Avoid wrapping the head if it's already properly structured
            )
        )
    )
)

;; A helper function for the findAndReplace function.
;; It handles the replacement of a single atom.
(= (replace $old $new $current) (if (== $old $current) $new $current))

;; A function to replace a specific atom
;;    with a new one from a list of atoms.
;; INFO: This function needs to change so that it can preserve the
;;        operator's position when MeTTa version is upgraded.
(= (findAndReplace $old $new $list) 
  (if (== $list ())
   $list 
   (let* ( 
    ($head (car-atom $list)) 
    ($tail (cdr-atom $list)) 
    ($rest (findAndReplace $old $new $tail))
        ) 
  (if (== $head $old) 
    (union ($new) $rest)
    (union ($head) $rest) 

  ) 
)))
;; A function that behaves like a do while loop.
;; It executes the functions in the given list and returns the last result.
;(: until (-> (-> $a Bool) (-> $a $a) $a $a))
(= (until $predicate $function $x) (if ($predicate $x) $x (let $y ($function $x) (until $predicate $function $y))))

;; A foldleft function like the implementation in Haskell.
;; It takes a binary function that expects two atoms and
;;    apply it recursively on a nested atom.
(: foldl (-> (-> $a $b $d) $b $c $d))
(= (foldl $f $acc $tuple)
   (if (== $tuple ())
       $acc
       (let $next (car-atom $tuple) (foldl $f ($f $next $acc) (cdr-atom $tuple)))
   )
)

;; Fold a tuple from right to left
(: foldr (-> (-> $a $b $b) $b $c $d))
(= (foldr $f $i $xs)
   (if (== $xs ())
       $i
       (let* (($h (car-atom $xs))
              ($t (cdr-atom $xs))
              ($ft (foldr $f $i $t)))
         ($f $h $ft))))

;; Apply a given function to every element of a tuple
(: map (-> (-> $a $b) $c $d))
(= (map $f $xs)
   (if (== $xs ())
       ()
       (let* (($h (car-atom $xs))
              ($t (cdr-atom $xs))
              ($fh ($f $h))
              ($ft (map $f $t)))
         (cons $fh $ft))))

;; Function: wrapper
;; Description: This function applies a predicate to an atom and returns the atom if the predicate is true, otherwise returns an empty expression.
;; Parameters:
;;   - $predicate: A function that takes an atom and returns a boolean value.
;;   - $x: The atom to which the predicate is applied.
;; Returns:
;;   - Expression: Returns the atom if the predicate evaluates to true, otherwise returns an empty expression.
(:wrapper (-> (-> $a Bool) $aa $aa))
(= (wrapper $predicate $x) (if (let $bool ($predicate $x) $bool) $x (empty)))

;; Filter function given a predicate
(: filter (-> (-> $a Bool) $aa $a))
(= (filter $predicate $list)
   (wrapper $predicate (superpose $list)))

;; INFO: Uncommnet the following two functions when using MeTTaLog.
;; ;; (:wrapperB (-> (-> $a $b Bool) $a $b $b))
;; (= (wrapperB $predicate $x $y) (if ($predicate $x $y) $y (empty)))
;;
;; (: filterB (-> (-> $a $b Bool) $a $bb $bb))
;; (= (filterB $predicate $x $list)
;;    (wrapperB $predicate $x (superpose $list)))

;; A function to remove all elements found in $common from a $tuple
(= (removeElement $common $tuple)
    (subtract $tuple $common))
;; A function that returns True if any of the input atoms are True and False otherwise
;; Example: input ==> (True True False), output ==> True
;;          input ==> (False False False), output ==> False
;;          input ==> (False True False), output ==> True
(: any (-> Atom Bool))
(= (any $bools) (isMember True $bools))

;; A trick to define `curry` in MeTTa without `lambda`
(: curry (-> (-> $a $b $c) (-> $a (-> $b $c))))
(= (((curry $f) $x) $y) ($f $x $y))

;; Add numbers in an atom list
(= (sum $list) (foldr + 0 $list))

;; Function to count atom occrence in a list of atoms.
(= (count $atom $list)
   (if (== $list ())
        0
        (sum (collapse (if (== $atom (superpose $list)) 1 (empty))))))

(= (unique-atom ()) ())
(= (unique-atom $list)
   (let* 
         (($tail (cdr-atom $list))
          ($head (car-atom $list))
          ($rest (if (memberfast $head $tail)
                         (unique-atom $tail)
                           (append ($head) (unique-atom  $tail))
                     ))
          )
          $rest
   ))

(: isSymbol (-> Expression Bool))
(= (isSymbol $expr) (== (get-type $expr) Symbol))


(: isUnit (-> Atom Bool))
(= (isUnit $expr) (== $expr ()))

(: isSingleAtom (-> Atom Bool))
(= (isSingleAtom $expr)
    (if (== (isUnit $expr) ()) False
        (if (== (get-type $expr) Expression)
            (if (== (len $expr) 1) True False)
            False
        )
    )


)


;; Function to replace a given atom from a space.
(: update-atom (-> Grounded Atom Atom (->)))
(= (update-atom $space $oatom $natom) (let $_ (remove-atom $space $oatom) (add-atom $space $natom)))

;; Function to replace a given atom from a space.
(: appendAtom (-> Atom Atom Atom))
(= (appendAtom $a $atom) (foldr cons ($a) $atom))

;; Return the maximum of two numbers.
(= (max $x $y) (if (< $x $y) $y $x))

;; A function to return a tuple of numbers from natural to a given number.
;; $x is the upperbound
;; $acc is the lowerbound wrapped with as a tuple.
;;    Example: (gen 5 (0)) => (5 4 3 2 1 0)
(= (gen $x $acc)
   (if (== (car-atom $acc) $x)
       $acc
       (let $lastInserted (car-atom $acc) (gen $x (cons (+ 1 $lastInserted) $acc)))))

;; A function to return head and tail of an atom in a tuple.
(= (decons $atom)
   (if (not (or (isSymbol $atom) (isUnit $atom)))
       ((car-atom $atom) (cdr-atom $atom))
       (Error Unit Or Symbol cannot be deconstructed)))

;; Function to create a tuple of tuples given two equal length list of atoms.
(= (zip $a $b)
   (if (or (isSingleAtom $a) (isSingleAtom $b))
       (((car-atom $a) (car-atom $b)))
       (let*
          (
            (($x $xs) (decons $a))
            (($y $ys) (decons $b))
            ($rest (zip $xs $ys))
          )
          (cons ($x $y) $rest)))
)

;; Similar to zip but instead of just creating a tuple of atoms,
;;  it performes an operation of $f on them and returns the resulting list of atoms.
(: zipWith (-> (-> $a $b $c) $d $e $f))
(= (zipWith $f $xs $ys)
   (if (== $xs ())                      ; We assume (arity $xs) == (arity $ys)
       ()
       (let* ((($xs-hd $xs-tl) (decons $xs))
              (($ys-hd $ys-tl) (decons $ys))
              ($head ($f $xs-hd $ys-hd))
              ($tail (zipWith $f $xs-tl $ys-tl)))
         (cons $head $tail))))

;; Finds length of a tuple
(= (len $expr)
    (if (== $expr ())
        0
        (let $tail (cdr-atom $expr)
            (+ 1 (len $tail))
        )
    )
)

;; replaceByIndex replaces an atom at a specific index position with $val -- 0 indexed counting is implied
(: replaceByIndex (-> Expression Number $t Expression))
(= (replaceByIndex $expr $index $new)
    (if (== $expr ())
        $expr
        (let*
            (
                ($first (car-atom $expr))
                ($tail (cdr-atom $expr))
            )
            (if (== $index 0)
                (if (== $tail ())
                    ($new)
                    (cons $new $tail)
                )
                (let $c (replaceByIndex $tail (- $index 1) $new)
                    (cons $first $c)
                )))))

;; Select atom by index and returns 
(= (selectByIndex $expr $index)
    (if (== $expr ())
        (Error (Index out of range) ())
        (if (== $index 0)
            (car-atom $expr)
            (let $tail (cdr-atom $expr)
                (selectByIndex $tail (- $index 1))
            ))))

(= (getNTs $grammarSpace)
    (let $ntSet (collapse 
                    (let $rule (get-atoms $grammarSpace)
                        (car-atom $rule)
                    )
                )
         (unique-atom  $ntSet)))


;; TODO: Use zipWith instead
;; compareElemets compares tuples element by element
(= (compareElements $first $second)
    (if (or (== $first ()) (== $second ()))
        ()
        (let*
            (
                ($f (car-atom $first))
                ($ft (cdr-atom $first))
                ($s (car-atom $second))
                ($st (cdr-atom $second))
                ($r  (== $f $s))
                ($c (compareElements $ft $st))
            )
                    (cons $r $c)
                )))
;; Function to empty a space with contents.
(= (clearSpace $space)
   (collapse (let $content (get-atoms $space) (remove-atom $space $content))))

;; Function that merges two sorted lists while keeping them sorted.
(= (merge-sort () $right $cmp) $right)
(= (merge-sort $left () $cmp) $left)

(= (merge-sort $left $right $cmp)
     (let* (
            (($lh $lt) (decons $left))
            (($rh $rt) (decons $right))
            ($res1 (merge-sort $lt $right $cmp))
            ($res2 (merge-sort $left $rt $cmp))
            )
       (if ($cmp $lh $rh)
         (cons $lh $res1)
         (cons $rh $res2)
         )
       )
     )

(: splitAt (-> Number Expression (Atom Atom)))
(= (splitAt $n $list)
   (case ($n $list)
     (
       ((0 $list) (() $list))
       (($_ ()) (() ()))
       (($n $list)
          (let*
             (
               (($x $xs) (decons $list))
               (($left $right) (splitAt (- $n 1) $xs))
             )
             ((cons $x $left) $right)
          )
       )
     )
   )
)

;; Merge sort function.
;; args:
;;   $list: list to be sorted
;;   $key: determines the order of the list. 
;;      Pass dec to sort in decreasing order
;;      Pass () otherwise.
(= (sort $list $key)
   (if (<= (len $list) 1)
       $list
       (let* (
               ($mid (floor-math (/ (len $list) 2)))
               (($left $right) (splitAt $mid $list))
               ($cmp (if (== dec $key) > <=))
             )
             (merge-sort (sort $left $key) (sort $right $key) $cmp)
       )
   )
)

(: repeat (-> Atom Number Atom))
(= (repeat $a $n)
   (if (== $n 0)
       ()
       (let $t (repeat $a (- $n 1)) (cons $a $t))
   )
)

(: take (-> Number Atom Atom))
(= (take $n $a)
    (case ($n $a)
          (
            (($n ()) ())
            ((0 $a) ())
            (($n $a)
              (let*
                (
                  (($h $t) (decons $a))
                  ($r (take (- $n 1) $t)))
                (cons $h $r))))))

(: drop (-> Number Atom Atom))
(= (drop $n $a)
    (case ($n $a)
      (
        (($n ()) ())
        ((0 $a) $a)
        (($n $a)
          (let*
            (
              (($h $t) (decons $a))
              ($r (drop (- $n 1) $t)))
            $r)))))

;;The below are list functions that maximizes utilities
(= (cadr-atom $list)
    (let $tail (cdr-atom $list) (car-atom $tail))
)

(= (caar-atom $list)
    (let $head (car-atom $list) (car-atom $head))
)

(= (cdar-atom $list)
    (let $head (car-atom $list) (cdr-atom $head))
)

(= (cddr-atom $list)
    (let $tail (cdr-atom $list) (cdr-atom $tail))
)


;; Function: swap
;; Description: Swaps the elements at the given indices in a list.
;; Parameters:
;;   - $list: The list in which elements will be swapped.
;;   - $first: The index of the first element.
;;   - $second: The index of the second element.
;; Returns:
;;   - List: A new list with the elements at $first and $second indices swapped.
(= (swap $list $first $second)
    (let*
        (
            ($first-item (selectByIndex $list $first))
            ($second-item (selectByIndex $list $second))
            ($replace-first-with-second (replaceByIndex $list $first $second-item))
            ($replace-second-with-first (replaceByIndex $replace-first-with-second $second $first-item))
        )
        $replace-second-with-first
    )
)



;; Function: getSmallestChildIndex
;; Description: Given a list and two indices, returns the index of the smaller value.
;;              If neither index exists in the list, returns an empty expression.
;; Parameters:
;;   - $list: The list to check.
;;   - $left: The first index.
;;   - $right: The second index.
;; Returns: Numeber if indexes exist, () if neither index exists
(= (getSmallestChildIndex $list $left $right)
    (let*
        (
            ($listLength (len $list))
            ($left-item
                (if (>= $left $listLength)
                    ()
                    (selectByIndex $list $left)
                )
            )
            ($right-item
                (if (>= $right $listLength)
                    ()
                    (selectByIndex $list $right)
                )
            )
            ($smaller-child
                (if (== (get-type $left-item) Number)
                    (if (== (get-type $right-item) Number)
                        (if (> $left-item $right-item)
                            $right
                            $left
                        )
                        $left
                    )
                    (if (== (get-type $right-item) Number)
                        $right
                        ()
                    )
                )
            )
        )
        $smaller-child
    )
)


;; Function: minHeap
;; Description: Ensures that the node at the given index satisfies the min-heap property.
;;              If the node is greater than the smallest child node, it swaps them recursively
;;              until the node is smaller than its children.
;; Parameters:
;;   - $list: The list representing the heap.
;;   - $index: The index of the node to be adjusted.
;; Returns: the modified list maintaining the min-heap structure from that index upwards.
(= (minHeap $list $index)
    (let*
        (
            ($left (+ 1 (* 2 $index)))
            ($right (+ 2 (* 2 $index)))
            ($indexItem (selectByIndex $list $index))
            ($smallestChildIndex (getSmallestChildIndex $list $left $right))
            ($smallestChildItem
                (if (== (get-type $smallestChildIndex) Number)
                    (selectByIndex $list $smallestChildIndex)
                    ()
                )
            )
            ($smaller
                (if (== (get-type $smallestChildItem) Number)
                    (if (> $indexItem $smallestChildItem)
                        $smallestChildIndex
                        $index
                    )
                    $index
                )
            )
        )
        (
            if (== $smaller $index)
                $list
                (let*
                    (
                        ($newList (swap $list $index $smaller))
                    )
                    (minHeap $newList $smaller)
                )
        )
    )
)



;; Function: heapifyItems
;; Description: Converts a list into a min-heap by calling `minHeap` on each parent node,
;;              starting from the last parent node and moving up to the root.
;; Parameters:
;;   - $list: The list to be transformed into a min-heap.
;;   - $index: The index of the current node being heapified.
;; Returns:
;;   - The modified list where all elements satisfy the min-heap property.
(= (heapifyItems $list $index)
    (if (< $index 0)
        $list
        (let $newList (minHeap $list $index)
            (heapifyItems $newList (- $index 1))
        )
    )
)



;; Function: heapify
;; Description: Converts a list into a min-heap by calling `heapifyItems`,
;;              starting from the last parent node.
;; Parameters:
;;   - $list: The list to be transformed into a min-heap.
;; Returns:
;;   - The modified list where all elements satisfy the min-heap property.
(= (heapify $list)
    (let*
        (
            ($listLength (len $list))
        )
        (heapifyItems $list (- (floor-math (/ $listLength 2)) 1))
    )
)



;; Function: parent
;; Description: Computes the parent index of a given node index in a binary heap.
;; Parameters:
;;   - $index: The index of the node whose parent index is to be determined.
;; Returns:
;;   - The parent index of the given node.
(= (parent $index) (floor-math (/ (- $index 1) 2)))



;; Function: isNodeLargerThanParent
;; Description: Checks if the value of a node at a given index is greater than or equal
;;              to the value of its parent node in a binary heap.
;; Parameters:
;;   - $list: The list representing the heap.
;;   - $index: The index of the node to compare with its parent.
;; Returns:
;;   - True if the node's value is greater than or equal to its parent's value,
;;     or if the node is the root. Otherwise, returns False.
(= (isNodeLargerThanParent ($list $index))
    (if (<= $index 0)
        True
        (let*
            (
                ($parent (parent $index))
                ($indexItem (selectByIndex $list $index))
                ($parentItem (selectByIndex $list $parent))
            )
            (>= $indexItem $parentItem)
        )
    )
)



;; Function: swapWithParent
;; Description: Swaps the node at a given index with its parent node and returns the swapped list
;;              along with the index of the parent node.
;; Parameters:
;;   - $list: The list representing the heap.
;;   - $index: The index of the node to be swapped with its parent.
;; Returns:
;;   - The swapped list and the parent index after the swap.
(= (swapWithParent ($list $index))
    (let*
        (
            ($parent (parent $index))
            ($swapped (swap $list $parent $index))
        )
        ($swapped $parent)
    )
)



;; Function: heapPush
;; Description: Adds an item to the end of the heap and recursively swaps the new node 
;;              with its parent until the node is larger than its parent, ensuring the heap property.
;; Parameters:
;;   - $list: The list representing the heap.
;;   - $item: The item to be added to the heap.
;; Returns:
;;   - The modified list where the new item has been added and the heap property is maintained.
(= (heapPush $list $item)
    (let*
        (
            ($appendedList (union $list ($item)))
            ($lastIndex (- (len $appendedList) 1))
            (($pushedList $index) (until isNodeLargerThanParent swapWithParent ($appendedList $lastIndex)))
        )
        $pushedList
    )
)



;; Function: heapPop
;; Description: Removes and returns the first item from the heap.
;;              It pops the last item, places it at the 0th index,
;;              and then applies the `minHeap` operation to restore the heap property.
;; Parameters:
;;   - $list: The list representing the heap.
;; Returns:
;;   - The first item removed from the heap and the modified list after the heap property is restored.
(= (heapPop $list)
    (let*
        (
            (($head $rest) (decons $list))
            ($lastIndex (- (len $rest) 1))
            (($splitList $lastItem) (splitAt $lastIndex $rest))
            ($newList (cons (superpose $lastItem) $splitList)) ; superpose to change expression to symbol, (41) -> 41
        )
        (let*
            (
                ($heap (minHeap $newList 0))
            )
            ($head $heap)
        )
    )
)



;; Function: <<
;; Description: Performs a bitwise left shift operation on a number.
;; Parameters:
;;   - $num: The number to be shifted.
;;   - $shift: The number of positions to shift the bits to the left.
;; Returns:
;;   - The result of the bitwise left shift operation.
(: << (-> Number Number Number))
(= (<< $num $shift) (* $num (pow-math 2 $shift)))


;; Function: >>
;; Description: Performs a bitwise right shift operation on a number.
;; Parameters:
;;   - $num: The number to be shifted.
;;   - $shift: The number of positions to shift the bits to the right.
;; Returns:
;;   - The result of the bitwise right shift operation.
(: >> (-> Number Number Number))
(= (>> $num $shift) (floor-math (/ $num (pow-math 2 $shift))))


!(~= 1 2) 
!(~= 1 1)

!(~= Something Nothing) 
!(~= Something Something) 
!(~= Something something) 

;; Tests for the function 'concatTuple'
!(concatTuple () (3 4))
!(concatTuple (1 2) (3 4)) 
!(concatTuple (1 2) ())
!(concatTuple () ()) 
;; Tests for the function 'Not'
!(Not (Not (Not A)))
!(Not (Not A)) 

;; Tests for the function 'isMember'
!(isMember 1 ()) 
!(isMember 2 (2 3 4 5)) 
!(isMember 3 (1 2 4 5)) 


!(setDifference (AND a b (NOT a) c (OR a b)) (a b (NOT a) (OR a b)) )
!(setDifference (AND a b (NOT a) c (OR a b)) (a c (NOT c) (NOT a)) )
!(setDifference (AND a b (NOT a) c (OR a b)) (a) )  
!(setDifference (AND a b (NOT a) c (OR a b v) v) (b (NOT a) v) ) 

;; Tests for findAndReplace function

!(findAndReplace A Z (B C A (A B C) F G A)) 
!(findAndReplace (A B C) Z (B C A (A B C) F G A)) 
!(findAndReplace G 1 (B C A (A B C) F G A)) 
!(findAndReplace Z 1 (B C A (A B C) F G A)) 
!(findAndReplace A Z (A C A (A B C) A G A)) 
!(findAndReplace F (A B C) (B C A (A B C) F G A))

;; Tests for until function

;; These are functions used for testing helper functions.

;; It returns True only if the input is zero.

;; Test for dummy function of until
!(isZero 1) 
!(isZero 0)

!(greaterThanTen 8)
!(greaterThanTen 0)
!(greaterThanTen 11)

!(isUnit (foo bar bae))
!(isUnit ())

!(isSingleAtom (foo bar bae)) 
!(isSingleAtom (foo))
!(isSingleAtom ()) 

!(decrement 1)
!(decrement -1)
!(decrement 100000)

!(increment 1)
!(increment -1)
!(increment 100000)

;; Test for actual until function

!(until isZero decrement 10)
!(until greaterThanTen increment 0)
!(until isUnit cdr-atom (foo bar bae))
!(until isSingleAtom cdr-atom (foo bar bae))

;; Test for map function

!(map increment (1 2 3 4))
!(map decrement (1 2 3 4))
!(map transformToUnit (A B C (A C D) E)) 
!(map isUnit (A B C (A C D) E))
!(map isUnit (map transformToUnit (A B C (A C D) E)))
!(map isZero (map decrement (1 2 3 4)))
!(map isZero (1 2 3 4))
!(map isZero (0 1 2 3 4))
!(map isSingleAtom (A B C (A C D) E))
!(map greaterThanTen (1 10 2 23 32 7 8 43 0 2))
!(map greaterThanTen (1 10 2 23 32 7 8 43 0))

;; Test count atom function
!(count expr (bop expr expr bop bop expr x y a expr u expr z a)) 
!(count bop (bop expr expr bop bop expr x y a expr u expr z a)) 
!(count x (bop expr expr bop bop expr x y a expr u expr z a)) 
!(count u (bop expr expr bop bop expr x y a expr u expr z a)) 
!(count f (bop expr expr bop bop expr x y a expr u expr z a)) 
!(count z (bop expr expr bop bop expr x y a expr u expr z a)) 
!(count expr ()) 
!(count expr (expr)) 
!(count expr (bop))

;; Test sum function
!(sum (1 2 3 4 5 6 7 8 9 10)) 
!(sum (1 1 1 1)) 
!(sum (1)) 

;; Test curry function
!(((curry +) 1) 2) 
!(((curry -) 5) 4) 

;; Test filter function
!(collapse (filter isUnit (9 10 () 5 4 ()))) 
!(collapse (filter isSingleAtom (9 10 (Hello) 5 4 (Nop) ()))) 
!(collapse (filter isZero (9 10 0 5 4 0))) 
!(collapse (filter greaterThanTen (9 10 12 5 4 28))) 

;; Test wrapper function for filter function
!(wrapper isZero 0) 
!(wrapper isZero 1) 
!(wrapper isUnit 1)
!(wrapper isUnit ()) 

;; Test foldr function
!(foldr + 0 (1 2 3))
!(foldr + 0 (1 2 3)) 

;; Test swap function
!(swap (0 1 2 3 4 5 6) 2 5) 
!(swap (0 1) 0 1) 

;; Test getSmallestChildIndex function
!(getSmallestChildIndex (5 10 12) 1 2) 
!(getSmallestChildIndex (5 10 12) 2 3)
!(getSmallestChildIndex (5 10 12) 3 4) 
!(getSmallestChildIndex (2 19 7 25 6 33 2 15 27 3 41) 9 10) 

;; Test minHeap function
!(minHeap (5 3 8 1 2) 0) 
!(minHeap (5 3 8 1 2) 1) 
!(minHeap (5 3 8 1 2) 4) 

;; Test heapifyItems function
!(heapifyItems (8 2 10 5 1 7 3) 2) 
!(heapifyItems (12 15 7 3 10 8 5) 1) 
!(heapifyItems (20 13 4 11 6 9 1) 0) 

;; Test heapify function
!(heapify (14 3 11 7 9 2 5)) 
!(heapify (25 17 8 19 4 10 6)) 
!(heapify (30 18 9 21 12 5 7)) 

;; Test parent function
!(parent 7)
!(parent 8) 

;; Test isNodeLargerThanParent function
!(isNodeLargerThanParent ((5 3 8 1 2) 0)) 
!(isNodeLargerThanParent ((5 3 8 1 2) 1)) 
!(isNodeLargerThanParent ((5 3 8 1 2) 2)) 
!(isNodeLargerThanParent ((5 3 8 1 2) 4)) 

;; Test swapWithParent function
!(swapWithParent ((5 3 8 1 2) 1)) 
!(swapWithParent ((5 3 8 1 2) 2)) 
!(swapWithParent ((5 3 8 1 2) 4)) 

; Test heapPush function
!(heapPush (2 3 5 7 9 11 14) 1) 
!(heapPush (2 3 5 7 9 11 14) 5) 

;Test heapPop function
!(heapPop (2 3 5 7 9 11 14)) 
!(heapPop (3 10 7 15 12 8 5)) 

;Test sort function
!(sort (1 2 3 0 10) dec) 
!(sort (1 2 3 0 10) ())

; Test left shift function
!(<< 2 4) 
!(<< 8 9) 
!(<< -10 4) 

; Test right shift function
!(>> 64 4) 
!(>> -32 5) 
!(>> 255 2) 