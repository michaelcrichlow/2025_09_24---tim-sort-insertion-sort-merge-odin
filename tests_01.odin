// tests_01.odin
package test

import "core:fmt"
import "core:math"
import "core:math/rand"

print :: fmt.println

// Set the minimum size of a "run". Shorter runs will be sorted
// using insertion sort. 32 is a common value.
MIN_RUN :: 32

/*
 * Sorts a portion of an array in-place using the insertion sort algorithm.
 * This is efficient for small arrays or nearly sorted data.
 *
 * @param arr: The slice to be sorted.
 * @param left: The starting index of the portion to sort.
 * @param right: The ending index of the portion to sort.
 */
insertion_sort :: proc(arr: []int, left: int, right: int) {
	for i in left + 1 ..= right {
		key_item := arr[i]
		j := i - 1

		// Move elements of arr[left..i-1] that are greater than key_item
		// to one position ahead of their current position.
		for j >= left && arr[j] > key_item {
			arr[j + 1] = arr[j]
			j -= 1
		}
		arr[j + 1] = key_item
	}
}

/*
 * Merges two sorted adjacent subarrays into one.
 * The first subarray is arr[l..m-1].
 * The second subarray is arr[m..r].
 *
 * @param arr: The main slice containing the subarrays.
 * @param l: The starting index of the first subarray.
 * @param m: The starting index of the second subarray.
 * @param r: The ending index of the second subarray.
 */
merge :: proc(arr: []int, l: int, m: int, r: int) {
	// Calculate lengths of the two temp subarrays
	len1 := m - l
	len2 := r - m + 1

	// Create temporary slices and copy data from the main array.
	// `defer delete(...)` ensures the memory is freed when the procedure exits.
	left_arr := make([]int, len1)
	defer delete(left_arr)
	right_arr := make([]int, len2)
	defer delete(right_arr)

	for i in 0 ..< len1 {
		left_arr[i] = arr[l + i]
	}
	for i in 0 ..< len2 {
		right_arr[i] = arr[m + i]
	}

	// Merge the temp slices back into the main slice arr[l..r]
	i, j, k := 0, 0, l
	for i < len1 && j < len2 {
		if left_arr[i] <= right_arr[j] {
			arr[k] = left_arr[i]
			i += 1
		} else {
			arr[k] = right_arr[j]
			j += 1
		}
		k += 1
	}

	// Copy any remaining elements from the left slice
	for i < len1 {
		arr[k] = left_arr[i]
		i += 1
		k += 1
	}

	// Copy any remaining elements from the right slice
	for j < len2 {
		arr[k] = right_arr[j]
		j += 1
		k += 1
	}
}

/*
 * Sorts a slice of integers using the Tim Sort algorithm.
 *
 * @param arr: The slice to be sorted.
 */
tim_sort :: proc(arr: []int) {
	n := len(arr)

	// Step 1: Sort individual subarrays (runs) of size MIN_RUN
	for i := 0; i < n; i += MIN_RUN {
		right := math.min(i + MIN_RUN - 1, n - 1)
		insertion_sort(arr, i, right)
	}

	// Step 2: Start merging runs. The size of runs to be merged
	// starts at MIN_RUN and doubles in each iteration.
	size := MIN_RUN
	for size < n {
		// Pick the starting point of the left subarray. We are going to merge
		// arr[left..left+size-1] and arr[left+size..left+2*size-1]
		for left := 0; left < n; left += 2 * size {
			
			// Find the midpoint (start of the right subarray) and the end point.
			mid := left + size
			right := math.min((left + 2 * size - 1), (n - 1))

			// If the midpoint is within the array bounds, a second subarray exists
			// and can be merged.
			if mid <= right {
				merge(arr, left, mid, right)
			}
		}
		size *= 2
	}
}


// Main procedure to run the program
main :: proc() {
	// In Odin, a slice literal `[]int{...}` is backed by a fixed-size array.
	// Assigning it to a variable makes it a mutable slice.
	a := []int{5, 3, 1, 4, 6, 2}
	
	fmt.println("Original array:", a)
	tim_sort(a)
	fmt.println("Sorted list using Tim Sort:", a)

	// Another example with more elements
	b := []int{64, 34, 25, 12, 22, 11, 90, 5, 77, 1}
	fmt.println("\nOriginal array:", b)
	tim_sort(b)
	fmt.println("Sorted list using Tim Sort:", b)

    c := make([dynamic]int)
    defer delete(c)

    for _ in 0 ..< 20 {
        append(&c, rand.int_max(200))
    }

    fmt.println("\nOriginal array:", c)
	tim_sort(c[:])
	fmt.println("Sorted list using Tim Sort:", c)
}

/*
OUTPUT:
Original array: [5, 3, 1, 4, 6, 2]
Sorted list using Tim Sort: [1, 2, 3, 4, 5, 6]

Original array: [64, 34, 25, 12, 22, 11, 90, 5, 77, 1]
Sorted list using Tim Sort: [1, 5, 11, 12, 22, 25, 34, 64, 77, 90]

Original array: [175, 73, 7, 58, 193, 187, 68, 181, 180, 10, 129, 57, 46, 126, 60, 123, 170, 140, 109, 112]
Sorted list using Tim Sort: [7, 10, 46, 57, 58, 60, 68, 73, 109, 112, 123, 126, 129, 140, 170, 175, 180, 181, 187, 193]
*/
