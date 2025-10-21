//! Implements the [MapSelfExt] extension trait.

/// Extension trait that allows to apply a closure
/// to a value with an always available method.
pub trait MapSelfExt: Sized {
    /// Apply an inmutable owned clousure operation over the value.
    fn map_self<F, R>(self, f: F) -> R
    where
        F: FnOnce(Self) -> R,
    {
        f(self)
    }

    /// Apply a mutable clousure referenced operation over the value.
    fn map_self_mut<F>(mut self, f: F) -> Self
    where
        F: FnOnce(&mut Self),
    {
        f(&mut self);
        self
    }
}

impl<T> MapSelfExt for T {}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn owned() {
        let value = 100.map_self(|x| x + 100);

        assert_eq!(value, 200);
    }

    #[test]
    fn borrow_mut() {
        let value = 100.map_self_mut(|x| *x += 100);

        assert_eq!(value, 200);
    }
}
